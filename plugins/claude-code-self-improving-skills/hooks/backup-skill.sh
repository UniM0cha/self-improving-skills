#!/bin/bash
# PreToolUse hook (Write|Edit|MultiEdit) — back up a learned SKILL.md before edit
# so validate-skill.sh can roll back a structure-breaking change. Silent; never
# blocks the edit (fail-safe).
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

printf '%s' "$payload" | $SIS_PYTHON "${CLAUDE_PLUGIN_ROOT}/scripts/backup_skill.py" 2>/dev/null || true
exit 0
