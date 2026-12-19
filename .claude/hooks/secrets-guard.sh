#!/bin/bash
command=$(jq -r '.tool_input.command // ""')
if printf '%s' "$command" | grep -Eq 'Secrets|firebase-adminsdk|(^|[^A-Za-z0-9_-])\.env([^A-Za-z0-9_.-]|$)'; then
  jq -n '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: "Secrets guard: Claude must not touch the Firebase service account key or backend/.env. Ask the user to run it with !"}}'
fi
exit 0
