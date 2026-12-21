#!/usr/bin/env python3
"""Check a Groq API key, list the models it can use, and explain its rate limits.

Usage:
    python groq_check.py                    # check the key and list models (uses no tokens)
    python groq_check.py --probe MODEL_ID   # also send one tiny request and show remaining quota

Reads GROQ_API_KEY from the environment, or from a .env file in the current folder.
Talks only to https://api.groq.com/openai/v1 (or GROQ_BASE_URL if set). Never prints the key.
Standard library only (Python 3.9+): no pip install needed.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

DEFAULT_BASE = "https://api.groq.com/openai/v1"
USER_AGENT = "groq-setup-skill/1.0"   # Python's default user agent can be blocked by Groq's CDN
DAILY = re.compile(r"per day|\((?:RPD|TPD)\)", re.I)


def read_dotenv(path: Path) -> dict:
    values = {}
    if path.is_file():
        for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, _, val = line.partition("=")
            key = key.strip().removeprefix("export ").strip()
            values[key] = val.strip().strip('"').strip("'")
    return values


def setting(name: str, dotenv: dict, default: str = "") -> str:
    return os.environ.get(name) or dotenv.get(name) or default


def request(method: str, url: str, key: str, body: dict | None = None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Authorization": f"Bearer {key}",
        "Content-Type": "application/json",
        "User-Agent": USER_AGENT,
    })
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            return resp.status, dict(resp.headers), json.loads(resp.read() or b"{}")
    except urllib.error.HTTPError as err:
        raw = err.read()
        try:
            payload = json.loads(raw)
        except ValueError:
            payload = {"error": {"message": raw.decode(errors="replace")[:300]}}
        return err.code, dict(err.headers), payload


def lower_keys(headers: dict) -> dict:
    return {k.lower(): v for k, v in headers.items()}


def error_message(payload: dict) -> str:
    err = payload.get("error")
    if isinstance(err, dict):
        return str(err.get("message", ""))
    return str(err or payload)[:300]


def explain_failure(status: int, headers: dict, payload: dict) -> str:
    msg = error_message(payload)
    h = lower_keys(headers)
    if status == 401:
        return ("The key was rejected (401). Check that it was copied in full, has no quotes or "
                "spaces around it, and has not been revoked in the Groq console.")
    if status == 403:
        return f"Access refused (403): {msg or 'no details'}. The key's organization may lack access."
    if status == 404:
        return f"Not found (404): {msg}. The model id may be misspelled or retired; run without --probe to list models."
    if status == 429:
        wait = h.get("retry-after", "?")
        if DAILY.search(msg) or (wait.replace(".", "", 1).isdigit() and float(wait) > 120):
            return ("DAILY limit reached (429). Retrying now will not help. "
                    f"Groq says to retry after {wait} s. Use another model or a local model until it resets.\n"
                    f"Groq's message: {msg}")
        return f"PER-MINUTE limit reached (429). Wait {wait} s and retry.\nGroq's message: {msg}"
    if status >= 500:
        return f"Groq had a server problem ({status}). Try again later and check Groq's status page."
    return f"Request failed ({status}): {msg}"


def show_limits(headers: dict) -> None:
    h = lower_keys(headers)
    def g(name):
        return h.get(f"x-ratelimit-{name}", "?")
    print("\nQuota (from Groq's response headers):")
    print(f"  Requests left today:       {g('remaining-requests')} of {g('limit-requests')}"
          f"   (resets in {g('reset-requests')})")
    print(f"  Tokens left this minute:   {g('remaining-tokens')} of {g('limit-tokens')}"
          f"   (resets in {g('reset-tokens')})")
    print("  (Groq: the 'requests' headers are the per-DAY limit, the 'tokens' headers the per-MINUTE limit.)")


def main() -> int:
    ap = argparse.ArgumentParser(description="Check a Groq API key and its limits.")
    ap.add_argument("--probe", metavar="MODEL_ID",
                    help="send one tiny chat request to MODEL_ID and show remaining quota")
    args = ap.parse_args()

    dotenv = read_dotenv(Path.cwd() / ".env")
    key = setting("GROQ_API_KEY", dotenv)
    base = setting("GROQ_BASE_URL", dotenv, DEFAULT_BASE).rstrip("/")
    if not key:
        print("No GROQ_API_KEY found. Put GROQ_API_KEY=gsk_... in .env (and keep .env out of git), "
              "or export it in your shell.")
        return 1
    print(f"Key: ...{key[-4:]}   Endpoint: {base}")

    try:
        status, headers, payload = request("GET", f"{base}/models", key)
    except urllib.error.URLError as err:
        print(f"Could not reach {base}: {err.reason}. Check the internet connection, VPN or proxy.")
        return 1
    if status != 200:
        print(explain_failure(status, headers, payload))
        return 1

    models = sorted(payload.get("data", []), key=lambda m: m.get("id", ""))
    print(f"\nKey works. {len(models)} models available:")
    for m in models:
        ctx = m.get("context_window")
        extra = f"  context {ctx:,}" if isinstance(ctx, int) else ""
        print(f"  {m.get('id', '?'):<45} {m.get('owned_by', '')}{extra}")

    if args.probe:
        body = {"model": args.probe, "messages": [{"role": "user", "content": "Say OK."}],
                "max_completion_tokens": 8}
        try:
            status, headers, payload = request("POST", f"{base}/chat/completions", key, body)
        except urllib.error.URLError as err:
            print(f"Probe failed to connect: {err.reason}")
            return 1
        print(f"\nProbe of {args.probe}: HTTP {status}")
        if status != 200:
            print(explain_failure(status, headers, payload))
            show_limits(headers)
            return 1
        show_limits(headers)
    return 0


if __name__ == "__main__":
    sys.exit(main())
