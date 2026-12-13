#!/usr/bin/env bash
# Instala a equipe SDLC Android em <repo>/.claude de forma determinística.
#
# Uso: bash install.sh <repo> --skills <pasta> [--dry-run] [--force]
#   <repo>            raiz do repositório Android (git)
#   --skills <pasta>  um arquivo por placeholder, com o bloco de skills já resolvido:
#                     SKILLS_DEVELOPER.md, SKILLS_CODE_REVIEWER.md, ..., SKILLS_ORCHESTRATOR.md
#   --dry-run         mostra o que faria, sem gravar
#   --force           sobrescreve arquivos editados à mão (use só com o ok do usuário)
#
# Garante: nada fora de <repo>/.claude; settings.json por merge (sem duplicar hooks); arquivos
# editados à mão não são sobrescritos (exit 2 com a lista); manifest com hashes para a próxima vez.
set -euo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
refs="$here/references"
ORCH=claudiosoaresdev-android-sdlc-orchestrator
MANIFEST=.claude/.android-sdlc-setup.json

repo=""; skills=""; dry=0; force=0
while [ $# -gt 0 ]; do
  case "$1" in
    --skills) skills="${2:?--skills precisa de uma pasta}"; shift 2 ;;
    --dry-run) dry=1; shift ;;
    --force) force=1; shift ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    -*) echo "install: opção desconhecida $1" >&2; exit 64 ;;
    *) repo="$1"; shift ;;
  esac
done
[ -n "$repo" ] && [ -n "$skills" ] || { sed -n '2,13p' "$0" >&2; exit 64; }

die() { echo "install: $*" >&2; exit 1; }
command -v jq >/dev/null || die "jq não encontrado (os hooks também precisam dele)."
repo=$(cd "$repo" && git rev-parse --show-toplevel 2>/dev/null) || die "$repo não é um repositório git."
skills=$(cd "$skills" && pwd) || die "pasta de skills não encontrada."
ls "$repo"/settings.gradle* >/dev/null 2>&1 || die "$repo não tem settings.gradle(.kts): não parece Android."

sha() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }

# ---------------------------------------------------------------- 1. montar em staging
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/.claude/agents" "$stage/.claude/commands" "$stage/.claude/hooks" "$stage/.claude/scripts" "$stage/.claude/skills/$ORCH"
cp "$refs"/agents/*.md "$stage/.claude/agents/"
cp "$refs"/commands/*.md "$stage/.claude/commands/"
cp "$refs"/hooks/*.sh "$stage/.claude/hooks/"
cp "$refs"/scripts/*.sh "$stage/.claude/scripts/"
cp "$refs/orchestrator.md" "$stage/.claude/skills/$ORCH/SKILL.md"

# substitui cada linha "{{SKILLS_X}}" pelo conteúdo de <skills>/SKILLS_X.md
missing=()
while IFS= read -r -d '' f; do
  for ph in $(grep -oE '\{\{SKILLS_[A-Z_]+\}\}' "$f" | sort -u | tr -d '{}'); do
    src="$skills/$ph.md"
    if [ ! -s "$src" ]; then missing+=("$ph"); continue; fi
    awk -v ph="{{$ph}}" -v src="$src" '
      $0 == ph { while ((getline line < src) > 0) print line; close(src); next } { print }
    ' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  done
done < <(find "$stage/.claude" -name '*.md' -print0)
if [ ${#missing[@]} -gt 0 ]; then
  die "faltam blocos de skills em $skills: $(printf '%s\n' "${missing[@]}" | sort -u | sed 's/$/.md/' | tr '\n' ' ')"
fi
left=$(grep -rlE '\{\{[A-Z_]+\}\}' "$stage/.claude" || true)
[ -z "$left" ] || die "placeholders sem resolver (precisam estar sozinhos na linha): ${left//$stage\//}"
chmod +x "$stage"/.claude/hooks/*.sh "$stage"/.claude/scripts/*.sh
for s in "$stage"/.claude/hooks/*.sh "$stage"/.claude/scripts/*.sh; do bash -n "$s" || die "sintaxe inválida em $(basename "$s")"; done

# ---------------------------------------------------------------- 2. comparar com o que já existe
old_manifest="{}"
[ -f "$repo/$MANIFEST" ] && old_manifest=$(cat "$repo/$MANIFEST")
new=(); same=(); update=(); conflict=()
while IFS= read -r -d '' f; do
  rel=${f#"$stage"/}
  dst="$repo/$rel"
  if [ ! -e "$dst" ]; then new+=("$rel"); continue; fi
  cur=$(sha "$dst"); next=$(sha "$f")
  if [ "$cur" = "$next" ]; then same+=("$rel"); continue; fi
  prev=$(jq -r --arg p "$rel" '.files[$p] // empty' <<<"$old_manifest")
  if [ "$cur" = "$prev" ]; then update+=("$rel"); else conflict+=("$rel"); fi
done < <(find "$stage/.claude" -type f -print0 | sort -z)

echo "Instalação em $repo/.claude"
echo "- novos: ${#new[@]} · atualizados: ${#update[@]} · iguais: ${#same[@]} · editados à mão: ${#conflict[@]}"
if [ ${#conflict[@]} -gt 0 ]; then
  pending=$(mktemp -d "${TMPDIR:-/tmp}/android-sdlc-pending.XXXXXX")
  for c in "${conflict[@]}"; do
    mkdir -p "$(dirname "$pending/$c")" && cp "$stage/$c" "$pending/$c"
    echo "  ! $c → diff -u \"$repo/$c\" \"$pending/$c\""
  done
  if [ "$force" -eq 0 ]; then
    echo "Nada foi gravado. Mostre as diferenças ao usuário e rode de novo com --force se ele aprovar." >&2
    exit 2
  fi
fi

# ---------------------------------------------------------------- 3. settings.json (merge)
settings="$repo/.claude/settings.json"
G='"$CLAUDE_PROJECT_DIR"/.claude/hooks/guard-git.sh'
R='"$CLAUDE_PROJECT_DIR"/.claude/hooks/guard-release.sh'
F='"$CLAUDE_PROJECT_DIR"/.claude/hooks/format.sh'
current_settings="{}"
if [ -f "$settings" ]; then
  current_settings=$(jq '.' "$settings") || die "$settings não é JSON válido; corrija antes."
fi
merged=$(jq --arg g "$G" --arg r "$R" --arg f "$F" '
  def add(event; matcher; cmd):
    .hooks[event] = ((.hooks[event] // []) as $arr
      | if any($arr[]?; any(.hooks[]?; .command == cmd)) then $arr
        else $arr + [{matcher: matcher, hooks: [{type: "command", command: cmd}]}] end);
  add("PreToolUse"; "Bash"; $g) | add("PreToolUse"; "Bash"; $r) | add("PostToolUse"; "Edit|Write"; $f)
' <<<"$current_settings")

if [ "$dry" -eq 1 ]; then
  echo "- dry-run: nada gravado. settings.json ficaria:"
  echo "$merged" | jq '.hooks'
  exit 0
fi

# ---------------------------------------------------------------- 4. gravar
while IFS= read -r -d '' f; do
  rel=${f#"$stage"/}
  mkdir -p "$(dirname "$repo/$rel")"
  cp -p "$f" "$repo/$rel"
done < <(find "$stage/.claude" -type f -print0)
echo "$merged" > "$settings"

files_json=$(cd "$stage" && find .claude -type f | sort | while read -r rel; do printf '%s\t%s\n' "$rel" "$(sha "$rel")"; done \
  | jq -Rn '[inputs | split("\t") | {(.[0]): .[1]}] | add')
version=$(sed -n 's/^  version: "\(.*\)"/\1/p' "$here/SKILL.md" | head -n 1)
jq -n --arg v "${version:-dev}" --argjson files "$files_json" '{installer: "android-sdlc-agents-setup", version: $v, files: $files}' > "$repo/$MANIFEST"

echo "- gravado. Hooks registrados em .claude/settings.json; manifest em $MANIFEST."
echo "Próximo passo: bash \"$here/scripts/test-hooks.sh\" \"$repo/.claude/hooks\""
