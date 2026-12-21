---
name: groq-setup
description: Set up and debug Groq (fast cloud LLM API) in a Python app or AI agent - API key handling, an OpenAI-compatible client that can switch to a local model, choosing a model, and handling rate limits (429 / RateLimitError) correctly, including telling a per-minute limit from a used-up daily quota. Use when the user builds with Groq, sees RateLimitError or 429 from Groq, asks which Groq model to use, or wants one config that works for both Groq and a local LM Studio model.
---

# Groq setup

Groq serves open models (Llama, GPT-OSS, Qwen and others) through an OpenAI-compatible API. Done right, the same code also runs against a local model (see the `lm-studio-setup` skill) by changing three settings.

## 1. Check the key and see what it can use

Run the bundled checker first. It uses only the Python standard library and talks only to Groq:

```bash
python scripts/groq_check.py                         # key works? which models? (uses no tokens)
python scripts/groq_check.py --probe <model-id>      # also shows today's remaining quota
```

It reads `GROQ_API_KEY` from the environment or from a `.env` file in the current folder, and never prints the key. Use its model list rather than model names from memory or old tutorials, because Groq adds and retires models often.

Key hygiene:

- The key lives in `.env` (and `.env` is in `.gitignore`) or in a secrets manager. It never goes in code, notebooks, Docker images, logs or screenshots.
- If a key was ever committed, revoke it in the Groq console. Deleting the commit is not enough.

## 2. One config for cloud and local

Use the OpenAI SDK with three environment variables, so switching between Groq and a local model is a config change, not a code change:

```bash
# .env  – Groq
LLM_BASE_URL=https://api.groq.com/openai/v1
LLM_API_KEY=gsk_...
LLM_MODEL=<model id from groq_check.py>

# .env  – LM Studio on another PC (see lm-studio-setup)
# LLM_BASE_URL=http://192.168.1.50:1234/v1
# LLM_API_KEY=lm-studio
# LLM_MODEL=<model id from /v1/models>
```

```python
import os
from openai import OpenAI

client = OpenAI(base_url=os.environ["LLM_BASE_URL"],
                api_key=os.environ["LLM_API_KEY"],
                max_retries=0)          # we handle retries ourselves – see section 4
MODEL = os.environ["LLM_MODEL"]
```

Groq's OpenAI compatibility has gaps. These fields return **400** if sent: `logprobs`, `logit_bias`, `top_logprobs`, `messages[].name`. `n` must be 1, and `temperature: 0` is treated as a tiny positive value. If a request works on OpenAI but fails on Groq with a 400, look for these fields first.

## 3. Choosing a model

- Pick from `groq_check.py`'s list. Prefer the smallest model that passes your own test cases. Smaller models are faster and usually have higher rate limits.
- For tool calling or strict JSON, test with your real prompts. Models differ a lot.
- Look up your actual limits on the account's limits page in the Groq console. The published tables are only the base limits for a plan.

## 4. Rate limits: per minute vs per day

Groq limits are per **organization** (every key in the org shares them). They come in several kinds: requests per minute and per day (RPM, RPD), and tokens per minute and per day (TPM, TPD). Going over returns **HTTP 429** (`openai.RateLimitError` in Python).

The two cases need opposite handling:

| What was hit | What to do |
|---|---|
| A **per-minute** limit (RPM/TPM) | Wait `retry-after` seconds, then retry. |
| A **daily** limit (RPD/TPD) | Stop. Retrying only burns time until the quota resets. Tell the user plainly that the daily quota is used up and when it resets, and offer a fallback (another model, or a local model). |

How to tell them apart:

- On a 429, Groq sets `retry-after` (in seconds). A wait of minutes or hours points to a daily limit.
- Groq's error message names the limit, for example `... on tokens per day (TPD): Limit 200000, Used ...`. This is Groq's current wording, not a documented contract, so fall back to `retry-after` if it changes.
- Every response carries `x-ratelimit-remaining-requests`, which counts requests left **today** (RPD), and `x-ratelimit-remaining-tokens`, which counts tokens left **this minute** (TPM). Both have matching `-limit-` and `-reset-` headers.

```python
import re, time
from openai import RateLimitError

class DailyLimitReached(Exception):
    """The daily quota is used up. Retrying will not help until it resets."""

DAILY = re.compile(r"per day|\((?:RPD|TPD)\)", re.I)

def chat(messages, max_attempts=4, **kwargs):
    for attempt in range(max_attempts):
        try:
            return client.chat.completions.create(model=MODEL, messages=messages, **kwargs)
        except RateLimitError as err:
            wait = float(err.response.headers.get("retry-after") or 2 ** attempt)
            if DAILY.search(str(err)) or wait > 120:
                raise DailyLimitReached(str(err)) from err
            if attempt < max_attempts - 1:
                time.sleep(wait)
    raise RuntimeError("Still rate-limited after retries")
```

Show the user a message that matches the case: "Groq's daily limit is used up; it resets in about N hours" is useful. "Something went wrong, try again" is not.

## 5. Use less quota

- Cached input tokens do not count toward Groq's rate limits. Keep the start of the prompt (system prompt, tool definitions) identical between calls so it can be cached.
- Set a sensible `max_completion_tokens` and keep prompts short. Send only the document chunk a step needs, not the whole file.
- Route simple steps (classification, extraction) to a smaller model and keep the big model for hard reasoning.
- **Tests must not call Groq.** Mock the client in unit tests, and record and replay real responses for a few integration tests. A test suite that calls the live API can use up a free daily quota in one run.

## 6. Error checklist

| Symptom | Likely cause |
|---|---|
| 401 | Key wrong, revoked, or has stray quotes or spaces from `.env` |
| 400 mentioning a field | One of the unsupported fields in section 2 |
| 404 / model not found | Model retired or misspelled. Re-run `groq_check.py`. |
| 429 | Rate limit. Use section 4 to tell per-minute from daily. |
| 5xx | Problem on Groq's side. Retry later and check Groq's status page. |
| Works locally, fails in Docker | The container doesn't have the `.env` values. Pass them with `env_file:` in docker-compose. |
