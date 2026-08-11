#!/bin/bash
# Formats the file Claude just edited, based on its extension.
# Silently does nothing if the relevant formatter isn't installed —
# edit this to match your actual toolchain.

INPUT=$(cat)
# Same jq-optional extraction as protect-files.sh — see the comment there.
if command -v jq >/dev/null 2>&1; then
  FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
else
  FILE_PATH=$(echo "$INPUT" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/.*:[[:space:]]*"(.*)"$/\1/')
fi

[ -z "$FILE_PATH" ] && exit 0
[ ! -f "$FILE_PATH" ] && exit 0

case "$FILE_PATH" in
  *.js|*.jsx|*.ts|*.tsx|*.json|*.css|*.md)
    command -v npx >/dev/null 2>&1 && npx --no-install prettier --write "$FILE_PATH" >/dev/null 2>&1
    ;;
  *.py)
    if command -v ruff >/dev/null 2>&1; then
      ruff format -q "$FILE_PATH"
      ruff check --fix -q "$FILE_PATH"
    elif command -v black >/dev/null 2>&1; then
      black -q "$FILE_PATH"
    fi
    ;;
  *.go)
    command -v gofmt >/dev/null 2>&1 && gofmt -w "$FILE_PATH"
    ;;
  *.rs)
    command -v rustfmt >/dev/null 2>&1 && rustfmt "$FILE_PATH"
    ;;
esac

exit 0
