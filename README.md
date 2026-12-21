# vetted-claude-skills

**37 Claude Code skills worth installing. Each one was reviewed before it made the list, and the installer is pinned to the exact version that was reviewed.**

[![Skills](https://img.shields.io/badge/skills-37-1f2a44)](#the-skills)
[![Last vetted](https://img.shields.io/badge/last%20vetted-2026--12--22-e8a33d)](docs/VETTING.md)
[![Check](https://github.com/wisebruiser05/vetted-claude-skills/actions/workflows/check.yml/badge.svg)](https://github.com/wisebruiser05/vetted-claude-skills/actions/workflows/check.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey)](LICENSE)

Skills are instructions and scripts that Claude Code follows and runs **on your machine**. There are thousands of them, and most lists link to whatever happens to be on a repo's `main` branch today.

This list is different:

- **Reviewed.** Every script was checked for network, file and process access, and every instruction file for remote fetches, hooks and credential use. [See the full report →](docs/VETTING.md)
- **Pinned.** The installer downloads the exact commit that was reviewed, never a newer one nobody has checked.
- **No duplicates.** One skill per job, so Claude doesn't have to pick between two that do the same thing.
- **From the source.** Nothing is copied into this repo. Skills come straight from their authors, under their own licences.
- **Rejections explained.** The [skills that didn't make it](docs/VETTING.md#rejected-and-why) are listed with the reason.

## Quick start

```bash
git clone https://github.com/wisebruiser05/vetted-claude-skills
cd vetted-claude-skills
./install.sh --list            # see what's here
./install.sh think agents      # install the packs you want
```

You need `git` and `bash` (macOS, Linux, or WSL / Git Bash on Windows). Skills go into `~/.claude/skills`. Open a new Claude Code session and they are ready.

There is no `curl | bash` one-liner, on purpose. You are installing code that runs on your machine, so read [`install.sh`](install.sh) first. It is short.

| Command | Does |
|---|---|
| `./install.sh --all` | install everything |
| `./install.sh mcp-builder teach` | install single skills |
| `./install.sh -n --all` | dry run: show what would change |
| `./install.sh --all` (again later) | update skills it installed to the newest reviewed version |
| `./install.sh -u teach` | uninstall (only touches skills this script installed) |

## The skills

Skills described as "Type /…" run only when you type that command. All others switch on by themselves when your request matches.


### Think and plan  ·  `./install.sh think`

| Skill | What it does for you | From | Licence |
|---|---|---|---|
| [idea-refine](https://github.com/addyosmani/agent-skills/tree/6d9652ef3c1d10676d2bd61284e66c86cd3c6b41/skills/idea-refine) | Turn a vague idea into a sharp, testable concept | addyosmani | MIT |
| [grill-me](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/productivity/grill-me) | Type /grill-me: Claude interviews you until your plan has no gaps | mattpocock | MIT |
| [grilling](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/productivity/grilling) | The interview engine behind /grill-me (rounds of numbered questions) | mattpocock | MIT |
| [spec-driven-development](https://github.com/addyosmani/agent-skills/tree/6d9652ef3c1d10676d2bd61284e66c86cd3c6b41/skills/spec-driven-development) | Write a clear spec before any code is written | addyosmani | MIT |
| [prototype](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/prototype) | Build a throwaway prototype to answer one design question | mattpocock | MIT |
| [research](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/research) | Research a question from primary sources and save the findings | mattpocock | MIT |
| [source-driven-development](https://github.com/addyosmani/agent-skills/tree/6d9652ef3c1d10676d2bd61284e66c86cd3c6b41/skills/source-driven-development) | Check every approach against official docs before coding it | addyosmani | MIT |
| [teach](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/productivity/teach) | Type /teach: learn a topic step by step across sessions | mattpocock | MIT |
| [handoff](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/productivity/handoff) | Type /handoff: compress this chat so a fresh session can continue | mattpocock | MIT |

### Build AI agents and tune Claude Code  ·  `./install.sh agents`

| Skill | What it does for you | From | Licence |
|---|---|---|---|
| [mcp-builder](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/mcp-builder) | Build MCP servers that give AI agents new tools | anthropics | Apache-2.0 |
| [context-engineering](https://github.com/addyosmani/agent-skills/tree/6d9652ef3c1d10676d2bd61284e66c86cd3c6b41/skills/context-engineering) | Set up the context an agent sees so its output stays sharp | addyosmani | MIT |
| [writing-for-agents](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/productivity/writing-for-agents) | Write skills, AGENTS.md and CLAUDE.md that agents actually follow | mattpocock | MIT |
| [claude-md-improver](https://github.com/anthropics/claude-plugins-official/tree/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-md-management/skills/claude-md-improver) | Audit and fix the CLAUDE.md files in a repo | anthropics | Apache-2.0 |
| [claude-automation-recommender](https://github.com/anthropics/claude-plugins-official/tree/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-code-setup/skills/claude-automation-recommender) | Suggest the hooks, subagents and MCP servers a repo would benefit from | anthropics | Apache-2.0 |
| [session-report](https://github.com/anthropics/claude-plugins-official/tree/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/session-report/skills/session-report) | HTML report of where your Claude Code tokens went | anthropics | Apache-2.0 |
| [git-guardrails-claude-code](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/misc/git-guardrails-claude-code) | Type /git-guardrails-claude-code: block force-push, reset --hard and friends | mattpocock | MIT |

### Write better code  ·  `./install.sh code`

| Skill | What it does for you | From | Licence |
|---|---|---|---|
| [security-and-hardening](https://github.com/addyosmani/agent-skills/tree/6d9652ef3c1d10676d2bd61284e66c86cd3c6b41/skills/security-and-hardening) | Check code that handles input, logins or data against the OWASP Top 10 | addyosmani | MIT |
| [api-and-interface-design](https://github.com/addyosmani/agent-skills/tree/6d9652ef3c1d10676d2bd61284e66c86cd3c6b41/skills/api-and-interface-design) | Design APIs and module boundaries that stay stable | addyosmani | MIT |
| [improve-codebase-architecture](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/improve-codebase-architecture) | Find the refactors that make a codebase easier for humans and agents | mattpocock | MIT |
| [codebase-design](https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/codebase-design) | Shared vocabulary for deep modules, used by improve-codebase-architecture | mattpocock | MIT |
| [webapp-testing](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/webapp-testing) | Drive your local web app in a real browser with Playwright | anthropics | Apache-2.0 |

### Websites: speed, accessibility, SEO  ·  `./install.sh web`

| Skill | What it does for you | From | Licence |
|---|---|---|---|
| [web-quality-audit](https://github.com/addyosmani/web-quality-skills/tree/afa8da942115f2961fdbfa80807ea0b232ff6c00/skills/web-quality-audit) | One audit covering speed, accessibility, SEO and best practices | addyosmani | MIT |
| [performance](https://github.com/addyosmani/web-quality-skills/tree/afa8da942115f2961fdbfa80807ea0b232ff6c00/skills/performance) | Make pages load faster | addyosmani | MIT |
| [core-web-vitals](https://github.com/addyosmani/web-quality-skills/tree/afa8da942115f2961fdbfa80807ea0b232ff6c00/skills/core-web-vitals) | Fix LCP, INP and CLS | addyosmani | MIT |
| [accessibility](https://github.com/addyosmani/web-quality-skills/tree/afa8da942115f2961fdbfa80807ea0b232ff6c00/skills/accessibility) | WCAG 2.2 accessibility audit and fixes | addyosmani | MIT |
| [seo](https://github.com/addyosmani/web-quality-skills/tree/afa8da942115f2961fdbfa80807ea0b232ff6c00/skills/seo) | Meta tags, structured data and sitemaps | addyosmani | MIT |
| [best-practices](https://github.com/addyosmani/web-quality-skills/tree/afa8da942115f2961fdbfa80807ea0b232ff6c00/skills/best-practices) | Modern web security and code-quality checks | addyosmani | MIT |
| [web-design-guidelines](https://github.com/vercel-labs/agent-skills/tree/18e8440f8e9eebe072fe1617bf19af957e942a97/skills/web-design-guidelines) | Review UI code against Vercel's Web Interface Guidelines | vercel-labs | not stated |

### React  ·  `./install.sh react`

| Skill | What it does for you | From | Licence |
|---|---|---|---|
| [react-best-practices](https://github.com/vercel-labs/agent-skills/tree/18e8440f8e9eebe072fe1617bf19af957e942a97/skills/react-best-practices) | Vercel's React and Next.js performance rules | vercel-labs | not stated |
| [composition-patterns](https://github.com/vercel-labs/agent-skills/tree/18e8440f8e9eebe072fe1617bf19af957e942a97/skills/composition-patterns) | React component patterns that scale | vercel-labs | not stated |

### Documents, design and writing  ·  `./install.sh docs`

| Skill | What it does for you | From | Licence |
|---|---|---|---|
| [doc-coauthoring](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/doc-coauthoring) | Co-write specs, proposals and design docs step by step | anthropics | not stated |
| [internal-comms](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/internal-comms) | Status reports, leadership updates, incident write-ups | anthropics | Apache-2.0 |
| [canvas-design](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/canvas-design) | Posters and visual art as PNG or PDF | anthropics | Apache-2.0 |
| [theme-factory](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/theme-factory) | Apply one of 10 themes (or a new one) to slides, docs and pages | anthropics | Apache-2.0 |
| [brand-guidelines](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/brand-guidelines) | Anthropic's brand colours and type, as a template for your own | anthropics | Apache-2.0 |
| [web-artifacts-builder](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/web-artifacts-builder) | Multi-component React + Tailwind + shadcn/ui artifacts | anthropics | Apache-2.0 |
| [client-proposal](skills/client-proposal) | Write a priced, signable client proposal (HTML + A4 PDF) without inventing facts | this repo | MIT |

**New here?** Start with `./install.sh think agents`, then add the rest as you need it.

## Original skill: client-proposal

[`skills/client-proposal`](skills/client-proposal) is written for this repo. It turns an RFP, meeting notes or an old proposal into a priced, signable proposal: one HTML file plus an A4 PDF with page numbers. Missing facts become visible **To confirm** chips instead of invented numbers, and the maths is checked before delivery. It comes with a brandable template (change three CSS variables) and a 50-line render script.

## Pair it with

- **[obra/superpowers](https://github.com/obra/superpowers)**: brainstorming, planning, TDD, debugging and subagent workflows. Install it as a plugin: `/plugin install superpowers@claude-plugins-official`.
- **[Better results with fewer tokens](docs/LOW-TOKEN-WORKFLOW.md)**: the workflow and habits that save the most tokens.

## Contributing

Suggest a skill with the [issue form](../../issues/new/choose). Pull requests that add or re-pin a skill must include the review notes. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits and licence

The skills belong to their authors: [Anthropic](https://github.com/anthropics/skills), [Matt Pocock](https://github.com/mattpocock/skills), [Addy Osmani](https://github.com/addyosmani/agent-skills), [Vercel](https://github.com/vercel-labs/agent-skills) and the [Claude plugins directory](https://github.com/anthropics/claude-plugins-official). Each keeps its own licence, shown in the tables above. "Not stated" means the upstream repo has no licence file: the installer downloads it from the author for your own use, and this repo never redistributes it.

This repo's own files (installer, docs, `client-proposal`) are [MIT](LICENSE).

An independent community project, not affiliated with or endorsed by Anthropic. "Claude" is a trademark of Anthropic.
