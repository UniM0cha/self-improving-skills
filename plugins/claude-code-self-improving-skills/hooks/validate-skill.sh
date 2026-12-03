#!/bin/bash
# PostToolUse hook (Write|Edit|MultiEdit) — validate & provenance-stamp learned
# SKILL.md files. Delegates to validate_skill.py. Silent for non-skill edits and
# fails safe to silent on any error.
set -uo pipefail

# Fast path: read the payload with a bash builtin and leave before any process
# starts when the edit cannot touch a SKILL.md. Resolving Python costs three or
# four process launches on Windows, enough to pass the timeout on a busy machine.
payload=''
IFS= read -r -d '' payload || true
case "$payload" in
  *SKILL.md*) ;;
  *) exit 0 ;;
esac

. "${CLAUDE_PLUGIN_ROOT}/hooks/python3.sh"
[ -n "$SIS_PYTHON" ] || exit 0

printf '%s' "$payload" | $SIS_PYTHON "${CLAUDE_PLUGIN_ROOT}/scripts/validate_skill.py" 2>/dev/null || true
exit 0
