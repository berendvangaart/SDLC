#!/bin/bash
# Structural checks for skills/*/SKILL.md. Usage: check-skills.sh [skills-dir]
# Exit 0 = all good; prints one "FAIL: ..." line per problem.
# Bash 3.2 compatible (macOS /bin/bash); uses only awk, sed, grep.

dir="${1:-skills}"
fails=0
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }

found=0
for d in "$dir"/*/; do
  [ -d "$d" ] || continue
  found=1
  d="${d%/}"
  folder=$(basename "$d")
  f="$d/SKILL.md"
  if [ ! -f "$f" ]; then fail "$folder: SKILL.md missing"; continue; fi

  # Frontmatter: lines between the first two '---' lines
  fm=$(awk 'NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}' "$f")
  if [ "$(head -n 1 "$f")" != "---" ] || [ -z "$fm" ]; then
    fail "$folder: missing frontmatter"; continue
  fi
  name=$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n 1)
  # description must be a single line (parsed with sed)
  desc=$(printf '%s\n' "$fm" | sed -n 's/^description:[[:space:]]*//p' | head -n 1)
  [ "$name" = "$folder" ] || fail "$folder: frontmatter name '$name' != folder name"
  if [ -z "$desc" ]; then
    fail "$folder: description missing"
  else
    case "$desc" in
      "Use when"*|"\"Use when"*|"'Use when"*) ;;
      *) fail "$folder: description must start with 'Use when'" ;;
    esac
  fi
  extra=$(printf '%s\n' "$fm" | grep -E '^[A-Za-z_-]+:' | grep -vE '^(name|description):')
  [ -z "$extra" ] || fail "$folder: frontmatter has keys besides name/description"

  lines=$(wc -l < "$f" | tr -d ' ')
  [ "$lines" -le 200 ] || fail "$folder: SKILL.md has $lines lines (max 200)"

  # Sibling references: backticked bare *.md / *.sh filenames must exist in folder
  set -f  # no globbing while splitting tokens
  for tok in $(grep -o '`[^`]*`' "$f" | tr -d '`' | tr ' ' '\n' | sort -u); do
    case "$tok" in */*|*\<*) continue ;; esac
    case "$tok" in
      intent.md|spec.md|plan.md|qa.md|SKILL.md|CLAUDE.md|CONTRIBUTING.md|README.md) continue ;;
      *.md|*.sh)
        printf '%s' "$tok" | grep -qE '^[A-Za-z0-9._-]+$' || continue
        [ -f "$d/$tok" ] || fail "$folder: referenced file '$tok' not found in skill folder" ;;
    esac
  done
  set +f

  grep -qF '../' "$f" && fail "$folder: SKILL.md contains '../'"
  grep -qF '/Users/' "$f" && fail "$folder: SKILL.md contains absolute path '/Users/'"
done

[ "$found" -eq 1 ] || fail "no skills found"

if [ "$fails" -eq 0 ]; then echo "OK: all skills pass"; exit 0; fi
exit 1
