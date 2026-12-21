# Better results with fewer tokens

The biggest token savings come from habits, not from installing more skills.

## The rule that matters most

**More agents usually means more tokens, not fewer.** Every subagent starts with an empty context and has to re-read the files it needs. Use them for work that is truly parallel, or to read a lot of material and return only the conclusion. Don't use them by default.

## A workflow that works

Uses [obra/superpowers](https://github.com/obra/superpowers) plus skills from this list.

| Step | Say | What runs | Why it saves effort |
|---|---|---|---|
| 1. Get clear | "Let's brainstorm X", or `/grill-me` | brainstorming / grilling | Decisions made up front are not redone later |
| 2. Write it down | "Write a spec", then "write a plan" | spec-driven-development, writing-plans | The plan becomes small, checkable steps |
| 3a. Build (normal) | "Execute the plan" | executing-plans | One agent works through it in order. Cheapest. |
| 3b. Build (large) | "Use subagents for this plan" | subagent-driven-development | A fresh agent per task keeps each context small |
| 3c. Independent parts | "Do these in parallel" | dispatching-parallel-agents | Only when the parts don't depend on each other |
| 4. Prove it works | (automatic) | verification-before-completion | Catches mistakes before you do |
| Hand over | `/handoff` | handoff | The next session starts from a short summary instead of the whole chat |

## Habits

1. **`/clear` between unrelated tasks.** Every turn re-sends the whole conversation, so old chat is a tax on every new message.
2. **Plan mode (Shift+Tab) for anything big.** Approving a plan is far cheaper than undoing work.
3. **Name files.** "Fix the retry logic in `api/client.py`" costs much less than "find the bug".
4. **Install fewer skills.** Every installed skill's description is loaded into every session. Turn off plugins you don't use in `/plugin`.
5. **Keep `CLAUDE.md` short.** It is read at the start of every session. The `claude-md-improver` skill helps trim it.
6. **Check where tokens go.** The `session-report` skill shows your most expensive prompts.
