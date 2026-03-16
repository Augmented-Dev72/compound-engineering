#!/bin/bash
# compound-engineering plugin — PreToolUse hook
# Blocks git commit when .verification/matrix.md has PENDING or FAIL rows.

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if ! echo "$COMMAND" | grep -q 'git commit'; then
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/../lib/config.sh" ]; then
  source "$SCRIPT_DIR/../lib/config.sh"
  load_compound_config 2>/dev/null
  ENABLED=$(get_config_value '.features.verification' 'true')
  if [ "$ENABLED" != "true" ]; then exit 0; fi
fi

MATRIX_PATH=""
if [ -n "$CLAUDE_PROJECT_DIR" ] && [ -f "$CLAUDE_PROJECT_DIR/.verification/matrix.md" ]; then
  MATRIX_PATH="$CLAUDE_PROJECT_DIR/.verification/matrix.md"
elif [ -f ".verification/matrix.md" ]; then
  MATRIX_PATH=".verification/matrix.md"
fi

[ -z "$MATRIX_PATH" ] && exit 0

UNRESOLVED=$(grep -E '\|\s*(PENDING|FAIL)\s*\|' "$MATRIX_PATH" 2>/dev/null)
[ -z "$UNRESOLVED" ] && exit 0

COUNT=$(echo "$UNRESOLVED" | wc -l | tr -d ' ')
MESSAGE="⛔ Verification gate: $COUNT acceptance criteria unresolved"$'\n'
while IFS= read -r line; do
  AC_NUM=$(echo "$line" | awk -F'|' '{gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2}')
  AC_DESC=$(echo "$line" | awk -F'|' '{gsub(/^[ \t]+|[ \t]+$/, "", $3); print $3}')
  AC_STATUS=$(echo "$line" | awk -F'|' '{gsub(/^[ \t]+|[ \t]+$/, "", $7); print $7}')
  MESSAGE+="  ${AC_STATUS}: #${AC_NUM} \"${AC_DESC}\""$'\n'
done <<< "$UNRESOLVED"
MESSAGE+="Resolve all ACs in .verification/matrix.md before committing."

echo "$MESSAGE" >&2
exit 1
