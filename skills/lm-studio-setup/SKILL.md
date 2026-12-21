---
name: lm-studio-setup
description: Connect a Python app or AI agent to a local model served by LM Studio, including LM Studio running on a different PC on the same network or an app running in Docker. Covers starting the server, Serve on Local Network, firewall, authentication tokens, the OpenAI-compatible base URL, a connection checker that diagnoses failures, and differences between local and cloud models. Use when the user mentions LM Studio, a local LLM on another computer, connection refused or timeout to a local model, or switching an agent between a cloud model and a local one.
---

# LM Studio setup

LM Studio runs open models on your own hardware and serves them through an OpenAI-compatible API, so code written for OpenAI or Groq works by changing the base URL. The usual difficulty is the network between your app and the machine running LM Studio.

## 1. On the machine running LM Studio

1. Download a model and load it. Choose a **context length** when loading. Prompts longer than that get cut off or fail, so set it to fit your longest prompt plus the answer.
2. Open the **Developer** tab and switch on **Start server**. Or use the CLI: `lms server start`.
3. **Only if the app runs on a different machine or in Docker:** in Developer → Server Settings, switch on **Serve on Local Network**. Or use the CLI: `lms server start --bind 0.0.0.0`.
4. Note the **Server Port** in Server Settings. LM Studio's examples use `1234`.
5. Recommended when serving on the network (needs LM Studio 0.4 or newer): turn on **Require Authentication**, then Manage Tokens → Create Token. Copy the token right away, because it is shown only once.
6. Find this machine's local IP address:
   - Windows: `ipconfig`, then the "IPv4 Address" (for example `192.168.1.50`)
   - macOS: `ipconfig getifaddr en0`
   - Linux: `hostname -I`
7. **Firewall:** the first time, Windows asks whether LM Studio may accept connections. Allow it on **Private** networks only. If you missed the prompt, add an inbound rule for LM Studio or the port in Windows Defender Firewall.

Never forward this port on your router or expose it to the internet. Anyone who can reach it can use your GPU, and without a token they don't even need a password.

## 2. Point the app at it

Use the same three settings as the `groq-setup` skill, so switching between cloud and local models is a config change:

```bash
LLM_BASE_URL=http://192.168.1.50:1234/v1   # the LM Studio machine's IP and port, ending in /v1
LLM_API_KEY=lm-studio                       # any non-empty text if auth is off; the token if it's on
LLM_MODEL=<id from /v1/models>
```

```python
import os
from openai import OpenAI
client = OpenAI(base_url=os.environ["LLM_BASE_URL"], api_key=os.environ["LLM_API_KEY"], timeout=300)
```

Give local models a long `timeout`. The first request can include loading the model into memory, and a large model on a modest GPU is slow.

### If the app runs in Docker

Inside a container, `localhost` means the container itself, not your computer.

- LM Studio on **another PC**: use that PC's IP (`http://192.168.1.50:1234/v1`). It still needs Serve on Local Network.
- LM Studio on the **same machine** as Docker: use `http://host.docker.internal:1234/v1`. On Linux, add `extra_hosts: ["host.docker.internal:host-gateway"]` to the service in docker-compose.

## 3. Check the connection

Run the bundled checker from the machine (or container) where the app runs. It uses only the Python standard library:

```bash
python scripts/lmstudio_check.py http://192.168.1.50:1234            # can I reach it? which models?
python scripts/lmstudio_check.py http://192.168.1.50:1234 --chat     # also send a test prompt
```

It reads a token from `LM_API_TOKEN` (or `--token`). It tests each step in order (address, port, API, auth, model, answer) and says in plain words which step failed and what to change.

## 4. Local models behave differently

- **Tool calling and strict JSON are less reliable** on small models. Test with your real prompts. Validate every JSON reply and retry once with the validation error included in the prompt.
- **Speed depends on your hardware.** Use fewer, shorter calls and stream long answers.
- **Model ids differ** from cloud ids. Read them from `/v1/models` and never hard-code a cloud model name.
- **No rate limits, but one GPU.** Parallel agents queue behind each other, so run steps one after another unless the machine has room.

## 5. Troubleshooting

| Symptom | Fix |
|---|---|
| Connection refused | The server isn't started, the port is wrong, or Serve on Local Network is off (the server is only listening on localhost) |
| Timeout | Wrong IP, a different Wi-Fi or subnet, the firewall blocking the port, or a VPN on either machine |
| 401 | Authentication is on: send the token as `LLM_API_KEY` |
| Model not found | Use an id exactly as listed by `/v1/models`, or load the model in LM Studio first |
| Empty or cut-off answers | Context length too small for the prompt. Reload the model with a larger context. |
| Very slow first reply | The model is loading. Later replies are faster. |
| Works on the host, fails in Docker | `localhost` inside the container. See section 2. |
