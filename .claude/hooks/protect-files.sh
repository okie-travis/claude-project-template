#!/bin/bash
# Blocks Claude from editing sensitive or generated files.
# Add/remove patterns to fit this repo.

INPUT=$(cat)
# jq is the documented dependency, but this hook is a safety check — it must
# not silently allow everything through just because jq isn't installed on
# this machine. Fall back to a plain-text extraction of file_path so the
# block still works either way.
if command -v jq >/dev/null 2>&1; then
  FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
else
  FILE_PATH=$(echo "$INPUT" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/.*:[[:space:]]*"(.*)"$/\1/')
fi

# Normalize Windows path separators so the patterns below match.
FILE_PATH="${FILE_PATH//\\//}"

PROTECTED_PATTERNS=(
  ".env"
  ".env."
  "package-lock.json"
  "pnpm-lock.yaml"
  "yarn.lock"
  ".git/"
  "id_rsa"
  ".pem"
)

for pattern in "${PROTECTED_PATTERNS[@]}"; do
  if [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "Blocked: '$FILE_PATH' matches protected pattern '$pattern'. Edit this file yourself if it really needs to change." >&2
    exit 2
  fi
done

exit 0
