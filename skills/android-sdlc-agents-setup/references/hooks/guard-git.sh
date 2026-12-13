#!/usr/bin/env bash
# PreToolUse(Bash), do projeto (.claude/hooks): bloqueia comandos git que exigem confirmação do usuário.
# Só age em repos do fluxo SDLC (com branch develop local).
# Exit 2 = bloqueia a chamada e devolve a mensagem (stderr) ao Claude.
set -euo pipefail

cmd=$(jq -r '.tool_input.command // empty')
[ -z "$cmd" ] && exit 0

root="${CLAUDE_PROJECT_DIR:-.}"
git -C "$root" show-ref --verify --quiet refs/heads/develop || exit 0

block() {
  echo "Bloqueado pelo guard-git: $1. Peça confirmação explícita ao usuário; se ele aprovar, ele mesmo roda o comando no terminal." >&2
  exit 2
}

grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+push([[:space:]]|$)' <<<"$cmd" \
  && block "git push (inclui --force)"
grep -Eq 'git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+reset[[:space:]].*--hard' <<<"$cmd" \
  && block "git reset --hard"
grep -Eq 'git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+branch[[:space:]](.*[[:space:]])?(-[a-zA-Z]*[dD][a-zA-Z]*|--delete)([[:space:]]|$)' <<<"$cmd" \
  && block "exclusão de branch (git branch -d/-D)"

if grep -Eq 'git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+merge([[:space:]]|$)' <<<"$cmd"; then
  current=$(git -C "${CLAUDE_PROJECT_DIR:-.}" branch --show-current 2>/dev/null || true)
  if [[ "$current" == "main" || "$current" == "master" ]] \
    || grep -Eq 'git[[:space:]]+(checkout|switch)[[:space:]]+(main|master)([[:space:]]|;|&|$)' <<<"$cmd"; then
    block "git merge em main"
  fi
fi

exit 0
