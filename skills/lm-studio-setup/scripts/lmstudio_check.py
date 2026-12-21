#!/usr/bin/env python3
"""Check that an app can reach an LM Studio server, step by step, and explain any failure.

Usage:
    python lmstudio_check.py http://192.168.1.50:1234          # reach it, list models
    python lmstudio_check.py http://192.168.1.50:1234 --chat   # also send a short test prompt
    python lmstudio_check.py URL --chat --model MODEL_ID       # test a specific model

A token for "Require Authentication" is read from --token or the LM_API_TOKEN environment variable.
Talks only to the URL you give. Standard library only (Python 3.9+).
"""
from __future__ import annotations

import argparse
import json
import os
import socket
import sys
import time
import urllib.error
import urllib.request
from urllib.parse import urlparse


def ok(msg: str) -> None:
    print(f"  OK    {msg}")


def fail(msg: str, fix: str) -> int:
    print(f"  FAIL  {msg}\n        Fix: {fix}")
    return 1


def normalise(url: str) -> tuple[str, str, int]:
    if "://" not in url:
        url = "http://" + url
    p = urlparse(url)
    host = p.hostname or ""
    port = p.port or 1234
    path = p.path.rstrip("/")
    if not path.endswith("/v1"):
        path += "/v1"
    return f"{p.scheme}://{host}:{port}{path}", host, port


def call(method: str, url: str, token: str, body: dict | None, timeout: float):
    headers = {"Content-Type": "application/json", "User-Agent": "lm-studio-setup-skill/1.0"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, json.loads(resp.read() or b"{}")
    except urllib.error.HTTPError as err:
        text = err.read().decode(errors="replace")[:300]
        return err.code, {"error": text}


def main() -> int:
    ap = argparse.ArgumentParser(description="Diagnose a connection to an LM Studio server.")
    ap.add_argument("url", help="LM Studio address, e.g. http://192.168.1.50:1234 (with or without /v1)")
    ap.add_argument("--chat", action="store_true", help="send a short test prompt")
    ap.add_argument("--model", help="model id to test (default: first listed)")
    ap.add_argument("--token", default=os.environ.get("LM_API_TOKEN", ""), help="auth token, if enabled")
    ap.add_argument("--timeout", type=float, default=5.0, help="seconds to wait for a connection")
    args = ap.parse_args()

    base, host, port = normalise(args.url)
    print(f"Checking {base}\n")

    # 1. Name -> address
    try:
        addr = socket.gethostbyname(host)
        ok(f"'{host}' resolves to {addr}")
    except (socket.gaierror, UnicodeError):
        return fail(f"cannot resolve '{host}'",
                    "check the address. Use the LM Studio machine's IP, e.g. 192.168.1.50.")
    if addr.startswith("127.") and os.path.exists("/.dockerenv"):
        print("  WARN  You are inside Docker: 'localhost' is this container, not your computer.\n"
              "        Use the LM Studio machine's IP, or host.docker.internal if it runs on this host.")

    # 2. Port reachable?
    try:
        with socket.create_connection((addr, port), timeout=args.timeout):
            ok(f"port {port} is open")
    except ConnectionRefusedError:
        return fail(f"connection refused on port {port}",
                    "start the server in LM Studio (Developer tab -> Start server), check the Server Port, "
                    "and if this app is on another machine or in Docker turn on 'Serve on Local Network'.")
    except (socket.timeout, TimeoutError):
        return fail(f"no answer from {addr}:{port} within {args.timeout:.0f}s",
                    "check the IP, that both machines are on the same network (no VPN), and that the "
                    "LM Studio machine's firewall allows the port on Private networks.")
    except OSError as err:
        return fail(f"cannot connect: {err}", "check the network connection between the two machines.")

    # 3. API answers? Auth?
    try:
        status, payload = call("GET", f"{base}/models", args.token, None, max(args.timeout, 10))
    except (urllib.error.URLError, socket.timeout, TimeoutError) as err:
        return fail(f"port is open but the API did not answer: {err}",
                    "make sure this port belongs to LM Studio and the URL ends in /v1.")
    if status == 401:
        return fail("the server requires authentication (401)",
                    "create a token in LM Studio (Server Settings -> Manage Tokens) and pass it with "
                    "--token or LM_API_TOKEN; in your app, use it as the API key.")
    if status != 200:
        return fail(f"/models returned HTTP {status}: {payload}", "check the URL ends in /v1.")
    models = [m.get("id", "?") for m in payload.get("data", [])]
    if not models:
        return fail("the server is up but lists no models", "download a model in LM Studio.")
    ok(f"API answered; {len(models)} model(s):")
    for m in models:
        print(f"          {m}")

    if not args.chat:
        print(f"\nAll good. In your app: LLM_BASE_URL={base}  LLM_MODEL=<one of the ids above>")
        return 0

    # 4. A real answer
    model = args.model or models[0]
    if model not in models:
        return fail(f"model '{model}' is not in the list", "use an id exactly as listed above.")
    print(f"\n  ...   asking {model} (the first request can be slow while the model loads)")
    started = time.time()
    body = {"model": model, "messages": [{"role": "user", "content": "Reply with the single word: ready"}],
            "max_tokens": 20, "temperature": 0}
    try:
        status, payload = call("POST", f"{base}/chat/completions", args.token, body, 600)
    except (urllib.error.URLError, socket.timeout, TimeoutError) as err:
        return fail(f"no answer from the model: {err}",
                    "check LM Studio's log; the model may be too large for this machine's memory.")
    if status != 200:
        return fail(f"chat returned HTTP {status}: {payload}",
                    "load the model in LM Studio, or enable Just-in-Time model loading.")
    seconds = time.time() - started
    try:
        text = (payload["choices"][0]["message"].get("content") or "").strip()
    except (KeyError, IndexError, TypeError):
        text = ""
    if not text:
        return fail("the model replied with empty text",
                    "reload the model with a larger context length, or try another model.")
    ok(f"model replied in {seconds:.1f}s: {text[:60]!r}")
    print(f"\nAll good. In your app: LLM_BASE_URL={base}  LLM_MODEL={model}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
