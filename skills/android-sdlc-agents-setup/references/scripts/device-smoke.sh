#!/usr/bin/env bash
# Smoke test em emulador ou device: instala o APK debug, abre o app e salva layout e screenshot.
# Uso: .claude/scripts/device-smoke.sh [serial] [--activity=.MainActivity]
# Saída em build/smoke/: layout.json, screen.png. Não apaga dados do app.
set -uo pipefail

serial=""; activity=""
for arg in "$@"; do
  case "$arg" in
    --activity=*) activity="${arg#--activity=}" ;;
    *) serial="$arg" ;;
  esac
done

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root" || exit 1

if ! command -v android >/dev/null 2>&1; then
  echo "smoke: CLI 'android' não encontrado. Instale com as instruções da skill android-cli." >&2
  exit 1
fi

apk=$(find app/build/outputs/apk/debug -name '*-debug.apk' 2>/dev/null | head -n 1)
if [ -z "$apk" ]; then
  echo "smoke: APK debug não encontrado. Rode .claude/scripts/verify.sh antes, ou ./gradlew assembleDebug." >&2
  exit 1
fi

if [ -n "$serial" ]; then
  dev_arg="--device=$serial"
  adb_arg=(-s "$serial")
else
  dev_arg=""
  adb_arg=()
fi

if [ -z "$dev_arg" ]; then
  n=$(adb devices | awk 'NR>1 && $2=="device"' | wc -l | tr -d ' ')
  if [ "$n" -ne 1 ]; then
    echo "smoke: $n devices conectados. Passe o serial como primeiro argumento (adb devices)." >&2
    exit 1
  fi
fi

out=build/smoke
mkdir -p "$out"

run_args=(--apks="$apk")
[ -n "$dev_arg" ] && run_args+=("$dev_arg")
[ -n "$activity" ] && run_args+=(--activity="$activity")

android run "${run_args[@]}" || { echo "smoke: falha ao instalar ou abrir o app." >&2; exit 1; }
sleep 3

layout_args=(--pretty -o "$out/layout.json")
[ -n "$dev_arg" ] && layout_args+=("$dev_arg")
android layout "${layout_args[@]}" || echo "smoke: layout falhou; use a captura de tela." >&2

shot_args=(-o "$out/screen.png")
[ -n "$dev_arg" ] && shot_args+=("$dev_arg")
android screen capture "${shot_args[@]}" || { echo "smoke: captura de tela falhou." >&2; exit 1; }

echo "smoke: ok. Leia $out/screen.png antes de qualquer outra ação."
