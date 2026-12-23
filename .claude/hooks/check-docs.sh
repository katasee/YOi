#!/usr/bin/env bash
cd "${1:-.}" || exit 2
root=$(git rev-parse --show-toplevel) && cd "$root" || exit 2

limit=200
plan_limit=100
problems=""
report() { problems="${problems}  - $1"$'\n'; }

files=$(git ls-files -co --exclude-standard | sort -u | while IFS= read -r f; do [ -e "$f" ] && printf '/%s\n' "$f"; done)
docs=$(printf '%s\n' "$files" | sed 's|^/||' | grep -E '(^|/)CLAUDE\.md$|(^|/)\.claude/rules/.*\.md$')

exists() {
  case "$1" in
    */) printf '%s\n' "$files" | grep -Fq -- "/$1" ;;
    *) printf '%s\n' "$files" | awk -v s="/$1" 'substr($0, length($0) - length(s) + 1) == s { found = 1; exit } END { exit !found }' ;;
  esac || git check-ignore -q -- "$1"
}

while IFS= read -r doc; do
  lines=$(wc -l < "$doc" | tr -d ' ')
  [ "$lines" -gt "$limit" ] && report "$doc has $lines lines, the limit is $limit"
  if [ "$doc" != "CLAUDE.md" ] && ! grep -Fq -- "\`$doc\`" CLAUDE.md; then
    report "$doc is missing from the table in CLAUDE.md"
  fi
  while IFS= read -r path; do
    [ -z "$path" ] && continue
    exists "$path" || report "$doc names \`$path\`, which does not exist"
  done <<< "$(grep -oE '`[A-Za-z0-9_.+-][A-Za-z0-9_.+/-]*(/|\.(swift|ts|js|mjs|md|json|html|css|toml|rules|plist|xcstrings|entitlements|sh))`' "$doc" | tr -d '`' | sort -u)"
done <<< "$docs"

if [ -f docs/plan.md ]; then
  lines=$(wc -l < docs/plan.md | tr -d ' ')
  [ "$lines" -gt "$plan_limit" ] && report "docs/plan.md has $lines lines, the limit is $plan_limit: move finished items to docs/plan-archive.md"
fi

[ -z "$problems" ] && exit 0
printf 'Documentation check failed:\n%s' "$problems"
exit 1
