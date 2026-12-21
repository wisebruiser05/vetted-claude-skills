#!/usr/bin/env bash
# vetted-claude-skills installer
#
# What this script does, and nothing more:
#   1. reads skills.tsv (next to this file)
#   2. downloads each chosen skill from its original GitHub repo at the exact
#      commit that was reviewed (never a newer, unreviewed version)
#   3. copies the skill folder into ~/.claude/skills (or --dest DIR)
# It never runs the skills' own scripts and never edits Claude Code settings.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$HERE/skills.tsv"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
MARKER=".vetted-claude-skills"
MODE=install
DRY=0
ALL=0
WANT=""

usage() {
  cat <<'EOF'
Usage: ./install.sh [options] <pack|skill>...

  ./install.sh --list               show every pack and skill
  ./install.sh think agents         install whole packs
  ./install.sh mcp-builder teach    install single skills
  ./install.sh --all                install everything

Options:
  -l, --list        list packs and skills, install nothing
  -a, --all         select every skill
  -n, --dry-run     show what would happen, change nothing
  -d, --dest DIR    install into DIR (default: ~/.claude/skills)
  -u, --uninstall   remove the named skills (only ones this script installed)
  -h, --help        show this help

Run it again later to update skills it installed to the newest reviewed version.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -l|--list) MODE=list ;;
    -a|--all) ALL=1 ;;
    -n|--dry-run) DRY=1 ;;
    -d|--dest)
      [ $# -ge 2 ] || { echo "--dest needs a folder" >&2; exit 1; }
      DEST="$2"; shift ;;
    -u|--uninstall) MODE=uninstall ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
    *) WANT="$WANT $1" ;;
  esac
  shift
done

[ -f "$MANIFEST" ] || { echo "skills.tsv not found next to install.sh" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git is required" >&2; exit 1; }

rows() { grep -v '^#' "$MANIFEST" | grep -v '^[[:space:]]*$'; }

if [ "$MODE" = list ]; then
  rows | awk -F'\t' '{ if ($2 != last) { printf "\n[%s]\n", $2; last = $2 } printf "  %-30s %s\n", $1, $8 }'
  echo
  echo "Install a pack: ./install.sh <pack>    One skill: ./install.sh <skill>    Everything: ./install.sh --all"
  exit 0
fi

if [ "$ALL" -eq 0 ] && [ -z "${WANT// /}" ]; then
  usage
  exit 1
fi

for w in $WANT; do
  if ! rows | awk -F'\t' -v w="$w" '$1 == w || $2 == w { found = 1 } END { exit !found }'; then
    echo "Unknown pack or skill: $w   (see ./install.sh --list)" >&2
    exit 1
  fi
done

# Selected skill names, one per line. Installing also pulls in skills a choice depends on.
DEPS=1
[ "$MODE" = uninstall ] && DEPS=0
SELECTED="$(rows | awk -F'\t' -v all="$ALL" -v want=" $WANT " -v deps="$DEPS" '
  all == 1 || index(want, " " $1 " ") || index(want, " " $2 " ") {
    print $1
    if (deps == 1 && $7 != "-") { n = split($7, d, ","); for (i = 1; i <= n; i++) print d[i] }
  }' | awk '!seen[$0]++')"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/vetted-skills.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

fetch() {  # repo commit -> prints a folder holding that commit
  local repo="$1" commit="$2" dir="$TMP/src-$2"
  if [ ! -d "$dir" ]; then
    echo "  downloading $repo @ ${commit:0:7}" >&2
    git init -q "$dir"
    git -C "$dir" fetch -q --depth 1 "https://github.com/$repo.git" "$commit"
    git -C "$dir" -c advice.detachedHead=false checkout -q FETCH_HEAD
  fi
  printf '%s\n' "$dir"
}

[ "$DRY" -eq 1 ] || mkdir -p "$DEST"
done_n=0; skip_n=0

while IFS=$'\t' read -r name _pack repo commit path license _needs _summary; do
  grep -qx "$name" <<< "$SELECTED" || continue
  case "$name" in ""|.*|*/*) echo "Bad skill name in skills.tsv: '$name'" >&2; exit 1 ;; esac
  target="$DEST/$name"

  if [ "$repo" = "." ]; then
    stamp="vetted-claude-skills:$(git -C "$HERE" rev-parse --short HEAD 2>/dev/null || echo local)"
  else
    stamp="$repo@$commit"
  fi

  if [ "$MODE" = uninstall ]; then
    if [ -f "$target/$MARKER" ]; then
      if [ "$DRY" -eq 1 ]; then echo "would remove   $name"; else rm -rf "$target"; echo "removed        $name"; fi
      done_n=$((done_n + 1))
    elif [ -e "$target" ]; then
      echo "left alone     $name (not installed by this script)"; skip_n=$((skip_n + 1))
    else
      echo "not installed  $name"; skip_n=$((skip_n + 1))
    fi
    continue
  fi

  verb="install"
  if [ -e "$target" ]; then
    if [ ! -f "$target/$MARKER" ]; then
      echo "skipped        $name (you already have a skill with this name)"; skip_n=$((skip_n + 1)); continue
    fi
    if [ "$(cat "$target/$MARKER")" = "$stamp" ]; then
      echo "up to date     $name"; skip_n=$((skip_n + 1)); continue
    fi
    verb="update"
  fi

  if [ "$DRY" -eq 1 ]; then
    echo "would $verb  $name   <- $repo/$path ($license)"; done_n=$((done_n + 1)); continue
  fi

  if [ "$repo" = "." ]; then src="$HERE/$path"; else src="$(fetch "$repo" "$commit")/$path"; fi
  [ -f "$src/SKILL.md" ] || { echo "No SKILL.md for $name at $repo/$path" >&2; exit 1; }

  stage="$TMP/stage-$name"
  cp -R "$src" "$stage"
  printf '%s\n' "$stamp" > "$stage/$MARKER"
  rm -rf "$target"
  mv "$stage" "$target"
  echo "${verb}ed$( [ "$verb" = install ] && echo '      ' || echo '       ')$name"
  done_n=$((done_n + 1))
done < <(rows)

echo
if [ "$MODE" = uninstall ]; then
  echo "Removed $done_n, skipped $skip_n."
elif [ "$DRY" -eq 1 ]; then
  echo "Dry run: $done_n would change, $skip_n unchanged. Nothing was written."
else
  echo "Done: $done_n installed or updated, $skip_n unchanged, in $DEST"
  echo "Start a new Claude Code session if the new skills don't show up yet."
fi
