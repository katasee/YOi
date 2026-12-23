#!/usr/bin/env bash
input=$(cat)
command=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
printf '%s' "$command" | grep -Eq '(^|[^[:alnum:]_-])git( +-[^ ]+( +[^ -][^ ]*)?)* +commit([^[:alnum:]_-]|$)' || exit 0

target=$(printf '%s' "$command" | sed -nE 's/.*git +-C +"?([^" ]+)"?.*/\1/p' | head -1)
[ -z "$target" ] && target=$(printf '%s' "$command" | sed -nE 's/^ *cd +"?([^" ;&]+)"?.*/\1/p' | head -1)
[ -d "$target" ] || target=$(printf '%s' "$input" | jq -r '.cwd // "."')

root=$(git -C "$target" rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -f "$root/.claude/hooks/check-docs.sh" ] || exit 0

if ! reason=$(bash "$root/.claude/hooks/check-docs.sh" "$root"); then
  jq -n --arg r "$reason" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
fi
exit 0
