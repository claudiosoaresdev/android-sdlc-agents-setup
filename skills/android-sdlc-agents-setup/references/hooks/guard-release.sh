#!/usr/bin/env bash
# PreToolUse(Bash), do projeto (.claude/hooks): bloqueia comandos que publicam ou disparam release.
# Vale em qualquer repo Android: publicar nunca é automático.
# Exit 2 = bloqueia a chamada e devolve a mensagem (stderr) ao Claude.
set -euo pipefail

cmd=$(jq -r '.tool_input.command // empty')
[ -z "$cmd" ] && exit 0

block() {
  echo "Bloqueado pelo guard-release: $1. Publicar exige o 'sim' explícito do usuário na conversa; se ele aprovar, ele mesmo roda o comando no terminal." >&2
  exit 2
}

grep -Eq '(^|[;&|[:space:]])fastlane([[:space:]]+[^;&|]*)?[[:space:]]+(supply|deliver|pilot|upload_to_play_store|upload_to_app_store|upload_to_testflight|firebase_app_distribution)([[:space:]]|$)' <<<"$cmd" \
  && block "upload de release via fastlane"
# Gradle: ./gradlew, gradlew, gradlew.bat ou gradle. Bloqueia tarefas publish* (Play Publisher, Maven remoto);
# publishToMavenLocal só grava em ~/.m2 e fica liberada.
if grep -Eq '(^|[;&|[:space:]])(\./)?gradlew?(\.bat)?[[:space:]]' <<<"$cmd"; then
  tasks=$(grep -oE '[^[:space:];&|]*publish[^[:space:];&|]*' <<<"$cmd" | grep -v 'publishToMavenLocal' || true)
  [ -n "$tasks" ] && block "publicação Gradle ($(echo $tasks))"
fi
grep -Eq 'firebase[[:space:]]+(deploy|appdistribution:distribute)' <<<"$cmd" \
  && block "deploy ou distribuição Firebase"
grep -Eq 'adb[[:space:]]+(-s[[:space:]]+[^[:space:]]+[[:space:]]+)?uninstall' <<<"$cmd" \
  && block "adb uninstall (apaga o app e os dados do device)"
grep -Eq 'bitrise[[:space:]]+(trigger|run)' <<<"$cmd" \
  && block "disparo de pipeline Bitrise pela CLI"

exit 0
