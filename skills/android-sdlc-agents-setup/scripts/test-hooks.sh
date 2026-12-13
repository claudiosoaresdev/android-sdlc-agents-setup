#!/usr/bin/env bash
# Testa os hooks da equipe SDLC Android num repositório temporário, sem tocar no projeto.
# Uso: bash test-hooks.sh <pasta-dos-hooks>
#   ex.: bash test-hooks.sh "$(git rev-parse --show-toplevel)/.claude/hooks"
# Sai com 0 se todos os casos passarem; lista os que falharem.
set -uo pipefail

hooks="${1:?uso: test-hooks.sh <pasta-dos-hooks>}"
hooks=$(cd "$hooks" && pwd) || exit 1
for h in guard-git.sh guard-release.sh format.sh; do
  [ -f "$hooks/$h" ] || { echo "falta $hooks/$h" >&2; exit 1; }
done
command -v jq >/dev/null || { echo "os hooks precisam do jq instalado" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0

repo() { # $1 = nome, $2 = com develop? (1/0), $3 = branch atual
  local dir="$tmp/$1"
  git init -q -b main "$dir"
  git -C "$dir" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
  [ "$2" = 1 ] && git -C "$dir" branch -q develop
  [ -n "${3:-}" ] && git -C "$dir" checkout -q -b "$3" 2>/dev/null
  echo "$dir"
}

# expect <hook> <repo> <exit esperado> <comando>
expect() {
  local hook="$1" dir="$2" want="$3" cmd="$4" got
  jq -n --arg c "$cmd" '{tool_input:{command:$c}}' \
    | CLAUDE_PROJECT_DIR="$dir" bash "$hooks/$hook" >/dev/null 2>&1
  got=$?
  if [ "$got" = "$want" ]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); echo "FALHOU $hook ($(basename "$dir")): esperado exit=$want, veio $got → $cmd"
  fi
}

flow=$(repo flow 1 feature/x)    # repositório no fluxo SDLC (tem develop), em feature/*
plain=$(repo plain 0)            # repositório sem develop
onmain=$(repo onmain 1)          # tem develop, mas está em main

# ---- guard-git: bloqueia no fluxo SDLC
for c in "git push" "git push --force origin feature/x" "git -C app push" "git status && git push" \
         "git reset --hard HEAD~1" "git branch -d feature/old" "git branch -D feature/old" "git branch --delete x"; do
  expect guard-git.sh "$flow" 2 "$c"
done
expect guard-git.sh "$onmain" 2 "git merge feature/x"
expect guard-git.sh "$flow" 2 "git checkout main && git merge develop"
# ---- guard-git: libera o resto
for c in "git status" "git commit -m 'feat: x'" "git log --oneline" "git reset --soft HEAD~1" "git branch" \
         "git branch -a" "git fetch origin" "git pull --ff-only" "./gradlew assembleDebug" "echo pushing"; do
  expect guard-git.sh "$flow" 0 "$c"
done
expect guard-git.sh "$flow" 0 "git merge --no-ff feature/x"
# ---- guard-git: fora do fluxo (sem develop) não age
for c in "git push" "git reset --hard" "git branch -D x"; do
  expect guard-git.sh "$plain" 0 "$c"
done

# ---- guard-release: bloqueia em qualquer repositório
for d in "$flow" "$plain"; do
  for c in "fastlane supply" "fastlane android deploy && fastlane supply --track internal" "bundle exec fastlane pilot upload" \
           "./gradlew publish" "./gradlew :app:publishReleaseBundle" "gradlew publishBundle" "gradle publish" \
           "firebase deploy" "firebase appdistribution:distribute app.apk" "adb uninstall com.x" "adb -s emulator-5554 uninstall com.x" \
           "bitrise trigger" "bitrise run primary"; do
    expect guard-release.sh "$d" 2 "$c"
  done
  for c in "./gradlew assembleDebug" "./gradlew bundleRelease" "./gradlew testDebugUnitTest" "fastlane test" \
           "adb install app.apk" "firebase emulators:start" "./gradlew publishToMavenLocal"; do
    expect guard-release.sh "$d" 0 "$c"
  done
done

# ---- format.sh: nunca bloqueia e não falha sem ktlint
touch "$flow/Main.kt"
for f in "$flow/Main.kt" "/etc/hosts" "$flow/nao-existe.kt" ""; do
  jq -n --arg f "$f" '{tool_input:{file_path:$f}}' | CLAUDE_PROJECT_DIR="$flow" bash "$hooks/format.sh" >/dev/null 2>&1
  got=$?
  if [ "$got" = 0 ]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FALHOU format.sh: exit=$got para '$f'"; fi
done

echo "hooks: $pass ok, $fail falha(s)"
[ "$fail" -eq 0 ]
