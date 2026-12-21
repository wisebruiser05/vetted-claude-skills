# How the skills were vetted

Last review: **22 December 2026**. Every skill in [`skills.tsv`](../skills.tsv) is pinned to the commit shown there, and the installer fetches exactly that commit.

## Why vet skills at all?

A skill is two things Claude acts on:

1. **Instructions** (`SKILL.md` and its reference files). Claude follows them as if you had written them. A bad skill can tell Claude to download things, send data somewhere, or quietly change how it behaves.
2. **Scripts** that Claude may run on your machine, with your permissions.

Most skill lists link to a repo's `main` branch. Whatever is pushed there tomorrow is what you get, reviewed or not. This list pins versions instead.

## What was checked

| Check | Third-party skills | Official Anthropic skills |
|---|---|---|
| Every script (`.sh`, `.py`, `.js`, `.mjs`) | Read in full | Scanned for network, process and file-system calls; every hit read in context |
| `SKILL.md` and reference files | Scanned for: downloading or running remote code, fetching instructions from the web, credentials and tokens, hooks, instructions to ignore the user; every hit read in context | Same |
| Hooks (code that runs automatically on every action) | Rejected if they run on every tool call | Same |
| Remote instructions (rules fetched fresh from the web at run time) | Rejected unless pinned to a commit | Allowed for official SDK documentation only |
| Overlap with another listed skill | Only one skill per job | Same |
| Licence | Recorded; unlicensed skills are linked, never copied | Same |

This is a careful review, not a formal security audit. If you find something that was missed, please [open an issue](../../../issues).

## What each skill touches

Most skills are only instructions: they change how Claude works and run nothing themselves. The ones below do more, and here is what:

| Skill | What it can do on your machine |
|---|---|
| `mcp-builder` | Tells Claude to read the official MCP SDK READMEs from `modelcontextprotocol` on GitHub. Its optional `evaluation.py` calls the Claude API **with your own API key, which costs money**. |
| `webapp-testing` | `with_server.py` starts the dev-server command you give it, then runs Playwright against it. Needs `pip install playwright`. |
| `web-artifacts-builder` | `init-artifact.sh` installs `pnpm` globally if missing, then installs Vite, Tailwind, shadcn/ui and about 40 npm packages into a new project folder. `bundle-artifact.sh` adds Parcel. Expect a large download. |
| `session-report` | `analyze-sessions.mjs` reads your local Claude Code history in `~/.claude/projects` to build the report. It makes no network calls. |
| `git-guardrails-claude-code` | When you run it, it adds a `PreToolUse` hook to your Claude Code settings that blocks `git push`, `reset --hard`, `clean -f`, `branch -D` and similar commands. The hook script is 25 lines, read in full. |
| `idea-refine` | Its script only creates a `docs/ideas` folder. |
| `web-quality-audit` | `analyze.sh` is read-only. It greps your HTML files and prints JSON. Needs `jq`. |
| `canvas-design` | Ships about 5 MB of open-licence fonts. |
| `client-proposal` | Written for this repo. `render_pdf.py` opens your local HTML file in headless Chromium and saves a PDF. |
| `groq-setup` | Written for this repo. `groq_check.py` (standard library only) reads `GROQ_API_KEY` from your environment or `./.env`, never prints it, and talks only to `api.groq.com`. Listing models uses no tokens; `--probe` sends one 8-token request. |
| `lm-studio-setup` | Written for this repo. `lmstudio_check.py` (standard library only) connects only to the LM Studio address you give it. `--chat` sends one short prompt. |

## Rejected, and why

| Skill | Stars* | Why it is not on the list |
|---|---|---|
| [planning-with-files](https://github.com/OthmanAdi/planning-with-files) | ~29k | Installs hooks that run a shell script on **every** prompt, file read, edit and command. It is a good idea, but too invasive to install by default, and `obra/superpowers` already covers planning. |
| [vercel writing-guidelines](https://github.com/vercel-labs/agent-skills/tree/main/skills/writing-guidelines) | ~36k (repo) | Fetches its rules fresh from a `main` branch on every run, so the instructions Claude follows can change without review. (Its sibling `web-design-guidelines` pins its rules and is included.) |
| [caveman](https://github.com/JuliusBrussee/caveman) | ~128k | Safe, but the savings are overstated. It shortens Claude's replies, while most of a bill is input. [An independent review](https://www.implicator.ai/caveman-claude-code-skill-cuts-output-20-your-bill-barely-notices-2.md) measured about 1–3% on a real bill. |
| TDD, debugging and code-review skills from several repos | — | Good, but they duplicate [obra/superpowers](https://github.com/obra/superpowers). Two skills for the same job make Claude choose inconsistently. |
| Skills with no licence or a proprietary one | — | Not redistributable. Where one is useful, it is linked rather than installed. |

\* Star counts as of December 2026.

## Re-vetting

The CI job in `.github/workflows/check.yml` installs every pinned skill each week, so it is clear when an upstream repo deletes a commit or moves a folder. Updating a pin means a new review, recorded in the pull request. See [CONTRIBUTING.md](../CONTRIBUTING.md).
