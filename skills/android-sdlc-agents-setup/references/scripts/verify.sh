#!/usr/bin/env bash
# Verificação do projeto Android: testes unitários, lint, build e (se configurado) formato.
# Uso: .claude/scripts/verify.sh [--dry-run] [--skip-lint] [--variant=debug|release]
# Nunca instala dependências nem altera arquivos fora de build/. Usa só o que o projeto declara.
set -uo pipefail

dry=0; skip_lint=0; variant=debug
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry=1 ;;
    --skip-lint) skip_lint=1 ;;
    --variant=*) variant="${arg#--variant=}" ;;
    *) echo "argumento desconhecido: $arg" >&2; exit 64 ;;
  esac
done

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root" || exit 1

if [ ! -x ./gradlew ]; then
  echo "verify: ./gradlew não encontrado; verificação não configurada." >&2
  exit 1
fi

V=$(printf '%s' "$variant" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')
tasks=("test${V}UnitTest")
[ "$skip_lint" -eq 0 ] && tasks+=("lint${V}")
tasks+=("assemble${V}")

# Formato: só se o plugin estiver declarado no build.
if grep -rqs -E 'ktlint|spotless' --include='*.gradle' --include='*.gradle.kts' --include='libs.versions.toml' .; then
  if grep -rqs 'spotless' --include='*.gradle' --include='*.gradle.kts' .; then
    tasks+=("spotlessCheck")
  else
    tasks+=("ktlintCheck")
  fi
fi

echo "verify: ./gradlew ${tasks[*]} --console=plain"
[ "$dry" -eq 1 ] && exit 0

./gradlew "${tasks[@]}" --console=plain
status=$?
echo "verify: exit=$status"
exit $status
