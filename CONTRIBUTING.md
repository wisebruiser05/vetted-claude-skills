# Contributing

Thanks for helping keep this list trustworthy. A skill earns a place by being **useful, safe and not a duplicate**.

## Suggest a skill

Open an issue with the "Suggest a skill" form. Link the repo and say what job it does better than what's already listed.

## Add or re-pin a skill (pull request)

1. Add one row to `skills.tsv`, in its pack's group. Use a full 40-character commit SHA, never a branch name.
2. Run `./tools/update-readme.sh` to refresh the README tables, then `./install.sh -n <skill>`, then `./install.sh <skill> --dest /tmp/try` to prove it installs.
3. In the PR description, fill in the review checklist from the template:
   - every script read, and what it touches (network, files, processes)
   - `SKILL.md` and reference files checked for remote fetches, hooks, credential use and instructions to ignore the user
   - the licence
   - why it doesn't duplicate a listed skill
4. If it does anything beyond giving instructions, add a line to the "What each skill touches" table in `docs/VETTING.md`.

Re-pinning to a newer commit needs a review of the **diff** since the old pin. Link the GitHub compare view in the PR.

## Not accepted

- Skills that install hooks running on every tool call, unless that is the whole point and it is clearly opt-in
- Skills that fetch their instructions from an unpinned URL at run time
- Copies of someone else's skill (link the original instead)
- Skills with no licence, unless the author confirms redistribution or use is fine
