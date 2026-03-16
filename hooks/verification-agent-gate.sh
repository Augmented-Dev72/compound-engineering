#!/bin/bash
# compound-engineering plugin — SubagentStop hook
# Warns when agents complete with unresolved verification ACs.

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
echo "⚠️  Verification: $COUNT acceptance criteria still unresolved in .verification/matrix.md" >&2
exit 0
