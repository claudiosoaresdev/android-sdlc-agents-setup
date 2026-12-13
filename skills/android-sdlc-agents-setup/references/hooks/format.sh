#!/usr/bin/env bash
# PostToolUse(Edit|Write), do projeto (.claude/hooks): formata arquivos Kotlin com o ktlint já instalado.
# Só age em repos do fluxo SDLC (com branch develop local).
# Nunca instala nada: usa apenas binários já presentes no PATH ou no projeto.
set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
root="${CLAUDE_PROJECT_DIR:-.}"

[ -z "$file" ] || [ ! -f "$file" ] && exit 0
git -C "$root" show-ref --verify --quiet refs/heads/develop || exit 0
case "$file" in
  "$root"/*) ;;
  *) exit 0 ;;
esac
case "$file" in
  */build/*|*/.gradle/*|*/generated/*) exit 0 ;;
esac

case "$file" in
  *.kt|*.kts)
    if command -v ktlint >/dev/null 2>&1; then
      ktlint --format "$file" >&2 || true
    fi ;;
esac
exit 0
