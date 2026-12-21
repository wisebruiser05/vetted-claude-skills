#!/usr/bin/env bash
# Regenerate the skill tables in README.md from skills.tsv (between the skills:start / skills:end markers).
set -euo pipefail
cd "$(dirname "$0")/.."

tables_file="$(mktemp)"
trap 'rm -f "$tables_file" README.md.tmp' EXIT
awk -F'\t' '
BEGIN { t["think"]="Think and plan"; t["agents"]="Build AI agents and tune Claude Code"; t["code"]="Write better code"
        t["web"]="Websites: speed, accessibility, SEO"; t["react"]="React"; t["docs"]="Documents, design and writing" }
/^#/ { next }
{ if ($2 != last) { printf "\n### %s  ·  `./install.sh %s`\n\n| Skill | What it does for you | From | Licence |\n|---|---|---|---|\n", t[$2], $2; last = $2 }
  if ($3 == ".") { src = "**this repo**"; url = $5 } else { split($3, a, "/"); src = a[1]; url = "https://github.com/" $3 "/tree/" $4 "/" $5 }
  printf "| [%s](%s) | %s | %s | %s |\n", $1, url, $8, src, $6 }' skills.tsv > "$tables_file"

count="$(grep -vc '^#' skills.tsv)"
awk -v f="$tables_file" '
  /<!-- skills:start/ { print; while ((getline line < f) > 0) print line; skip = 1; next }
  /<!-- skills:end -->/ { skip = 0 }
  !skip' README.md > README.md.tmp
sed -E "s/badge\/skills-[0-9]+-/badge\/skills-$count-/; s/^\*\*[0-9]+ Claude Code skills/**$count Claude Code skills/" README.md.tmp > README.md
echo "README updated: $count skills"
