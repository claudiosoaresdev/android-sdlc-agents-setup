---
name: "android-sdlc-agents-setup"
description: Use quando o usuário quiser instalar, reinstalar ou atualizar no projeto Android atual (na pasta .claude do repositório, versionada) a equipe de agentes do SDLC Android — orquestrador, requirements-analyst, architect, ux-ui, planner, developer, code-reviewer, test-writer, security-reviewer, performance-reviewer, ai-engineer, release-engineer e docs-writer — com os comandos /feature /brainstorm /plan /review /merge-develop /run /test /release, os hooks de git e de release e os scripts de verificação e smoke test em device. Usa as skills do Superpowers, as skills oficiais Android e os MCPs (maestro, bitrise, figma, firebase) já instalados. Triggers - "configurar agentes Android no projeto", "setup do SDLC Android", "equipe de agentes android", "atualizar os agentes android depois de instalar skills novas", /android-sdlc-agents-setup.
license: MIT
metadata:
  author: claudiosoaresdev
  version: "1.0.0"
---

# android-sdlc-agents-setup

Instala **no projeto Android atual**, em `<repo>/.claude`, uma equipe de agentes pensada para Android com IA. Os arquivos ficam versionados no repositório: quem clonar o repo recebe `/feature`, `/run`, `/test` e os demais comandos sem configuração própria.

A equipe é coordenada pelo orquestrador (`claudiosoaresdev-android-sdlc-orchestrator`), que roda as fases, executa as skills interativas e delega cada fase a um subagente.

## Arquivos desta skill

Todos os templates ficam em `references/`. Esta skill é a única com `SKILL.md`.

| Arquivo | Conteúdo |
| --- | --- |
| `references/agents/<agente>.md` (12) | Subagentes da equipe (ver tabela de agentes abaixo) |
| `references/commands/<comando>.md` (8) | Comandos: feature, brainstorm, plan, review, merge-develop, run, test, release |
| `references/orchestrator.md` | Skill do orquestrador `claudiosoaresdev-android-sdlc-orchestrator` |
| `references/hooks/guard-git.sh`, `guard-release.sh`, `format.sh` | Hooks (PreToolUse e PostToolUse) |
| `references/scripts/verify.sh`, `device-smoke.sh` | Scripts de verificação do build e smoke test em device |
| `references/skills-catalog.md` | Catálogo para preencher os placeholders `{{SKILLS_*}}` |

## Equipe

| Agente | Modelo | Fase | Papel |
| --- | --- | --- | --- |
| `requirements-analyst` | sonnet | 2 | Requisitos, critérios e rascunho dos `CT-n` (consultor do brainstorming) |
| `architect` | opus | 2 | Opções técnicas, módulos, navegação, ADR em `docs/adr/` |
| `ux-ui` | sonnet | 2, 6 | Fluxos, estados, Compose, acessibilidade, copy; depois valida o app no emulador |
| `planner` | sonnet | 3 | Plano em `docs/plans/` (`superpowers:writing-plans`) |
| `developer` | sonnet | 4 | Implementador SDD, uma tarefa por vez (TDD, Compose, Gradle) |
| `code-reviewer` | opus | 4, 7 | Modos `spec`, `quality` e `final` |
| `test-writer` | sonnet | 5 | Lacunas de `CT-n`, testes unitários, instrumentados e fluxos Maestro |
| `security-reviewer` | opus | 7 | Manifest, Intents, permissões, IPC, dados e políticas da Play |
| `performance-reviewer` | opus | 7 | Recomposição, ANR, startup, jank, tamanho do APK/AAB |
| `ai-engineer` | opus | 2, 4, 7 | Quando a feature tem IA: on-device (LiteRT, ML Kit), Gemini, agentes e AppFunctions |
| `release-engineer` | sonnet | 9 | Build de release, Bitrise, fastlane, tracks da Play (só com confirmação) |
| `docs-writer` | sonnet | 9 | README, docs e `CHANGELOG.md` |

O orquestrador não é subagente. É uma skill que a sessão principal carrega.

## Destinos

`<repo>` é a raiz do repositório atual (`git rev-parse --show-toplevel`). Sem repositório git, pare e peça ao usuário para rodar `git init` ou indicar a pasta do projeto.

| Destino | Origem |
| --- | --- |
| `<repo>/.claude/agents/<agente>.md` (12) | `references/agents/` |
| `<repo>/.claude/commands/<comando>.md` (8) | `references/commands/` |
| `<repo>/.claude/skills/claudiosoaresdev-android-sdlc-orchestrator/SKILL.md` | `references/orchestrator.md` |
| `<repo>/.claude/hooks/guard-git.sh`, `guard-release.sh`, `format.sh` | `references/hooks/` |
| `<repo>/.claude/scripts/verify.sh`, `device-smoke.sh` | `references/scripts/` |
| `<repo>/.claude/settings.json` (registro dos hooks) | merge, ver passo 4 |

**Nunca escreva em `~/.claude`.** Tudo vai para o `.claude/` do projeto. Não mexa em `CLAUDE.md`, `AGENTS.md`, código ou arquivos fora de `.claude/`. Os agentes não embutem comandos de build: leem `CLAUDE.md`/`AGENTS.md` e, se não houver, derivam os comandos do `build.gradle(.kts)`, do `gradlew` e dos scripts em `.claude/scripts/`.

Os arquivos em `references/` são a fonte da verdade: copie e substitua só os placeholders `{{SKILLS_*}}`. Não reescreva os agentes de cabeça.

## Passo 1 — Levantar (só leitura)

```bash
root=$(git rev-parse --show-toplevel) && cd "$root"
ls -la .claude/agents .claude/commands .claude/hooks .claude/scripts .claude/skills/claudiosoaresdev-android-sdlc-orchestrator 2>&1
jq '.hooks' .claude/settings.json 2>&1
ls settings.gradle* build.gradle* gradlew app/build.gradle* app/src/main/AndroidManifest.xml gradle/libs.versions.toml 2>/dev/null
```

- **Projeto Android**: confirme `settings.gradle(.kts)` e `app/build.gradle(.kts)` ou `AndroidManifest.xml`. Se não for Android, pare e diga ao usuário.
- **Recursos do app**: leia `gradle/libs.versions.toml` e os `build.gradle(.kts)` para detectar: Compose, Wear OS, Android Auto/Automotive, TV (`androidx.tv`), XR/glasses, Navigation 3, Room, Hilt/Koin, Firebase, Play Billing, Credential Manager, CameraX, Media3/Cast, LiteRT, ML Kit GenAI, Gemini/Firebase AI Logic, AppFunctions, Bitrise (`bitrise.yml`), fastlane (`fastlane/`). Anote: isso decide as skills condicionais do passo 2.
- **Views XML**: se houver `res/layout/*.xml` e pouco Compose, marque migração.
- **Skills instaladas**: a lista de skills desta sessão é a fonte que vale. Conferência em disco: `ls ~/.claude/skills ~/.claude/plugins/cache/*/*/*/skills 2>/dev/null`.
- **MCPs**: confirme `claude mcp list`. Observe quais servidores aparecem como conectados: `maestro`, `bitrise`, `figma`, `plugin:firebase:firebase`. Os que não estiverem conectados viram aviso na entrega, e os agentes que dependem deles degradam para CLI (`maestro test`, `fastlane`, `android`).
- **Arquivos já existentes** com o mesmo nome: compare com o que você vai gravar. Se forem iguais a uma instalação anterior desta skill, sobrescreva. Se tiverem sido editados à mão ou forem de outra origem, mostre o diff e pergunte antes.
- **Instalação global** (`~/.claude/agents`, `~/.claude/commands`, hooks globais): não toque. Avise o usuário na entrega e recomende remover quando houver conflito de nomes.

## Passo 2 — Resolver as skills

Siga `references/skills-catalog.md` e preencha `{{SKILLS_<AGENTE>}}` (maiúsculas com `_`, ex. `{{SKILLS_CODE_REVIEWER}}`) e `{{SKILLS_ORCHESTRATOR}}`:

1. Só skills instaladas, com o nome exato da lista da sessão (com prefixo de plugin, ex. `superpowers:writing-plans`).
2. Inclua as skills "Sempre" e **só as skills de stack que batem com o projeto** (levantadas no passo 1). Escreva-as sem condição de stack; mantenha a condição só quando depende da tarefa.
3. Stack prevista mas não instalada (ex. o usuário disse que vai usar Wear OS e a skill `wear-compose-m3` não existe): pergunte se deve seguir sem ela.
4. `requirements-analyst` não tem `Skill` nem bloco de skills.
5. Skills interativas ou que despacham subagentes (`brainstorming`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`, `writing-skills`) só entram no orquestrador.
6. MCPs: cite o servidor e as tools no corpo do agente só se ele estiver conectado. Não invente nomes de tool; use os que aparecem em `ToolSearch`.

## Passo 3 — Gravar

Grave cada arquivo de `references/` no destino da tabela, com os placeholders resolvidos. O conteúdo do orquestrador vai para `SKILL.md` no destino, sem o nome `orchestrator.md`. `chmod +x` nos hooks e nos scripts.

Antes de gravar, confira a sintaxe dos shell scripts:

```bash
for f in .claude/hooks/*.sh .claude/scripts/*.sh; do bash -n "$f" && echo "ok $f"; done
```

## Passo 4 — Registrar os hooks no `<repo>/.claude/settings.json`

Carregue a skill `update-config` e faça **merge** no `settings.json` do projeto (não no `settings.local.json`, nem no `~/.claude/settings.json`), sem tocar nas outras chaves nem nos hooks existentes:

- `PreToolUse`, matcher `Bash`, comando `"$CLAUDE_PROJECT_DIR"/.claude/hooks/guard-git.sh`
- `PreToolUse`, matcher `Bash`, comando `"$CLAUDE_PROJECT_DIR"/.claude/hooks/guard-release.sh`
- `PostToolUse`, matcher `Edit|Write`, comando `"$CLAUDE_PROJECT_DIR"/.claude/hooks/format.sh`

Se já houver entrada com o mesmo comando, não duplique.

Os hooks de git só agem em repositórios com branch `develop` local. O hook de release age sempre, porque publicar não depende do fluxo. O `format.sh` só usa formatter já instalado (`ktlint` no PATH); nunca instala nada.

## Passo 5 — Verificar

```bash
cd "$(git rev-parse --show-toplevel)"
grep -rn '{{' .claude/agents .claude/commands .claude/skills/claudiosoaresdev-android-sdlc-orchestrator .claude/hooks .claude/scripts || echo "sem placeholders"
for f in .claude/agents/*.md; do head -6 "$f" | grep -E '^(name|model|tools):'; done
jq '.hooks' .claude/settings.json
```

Teste os hooks num repositório temporário no scratchpad, com `CLAUDE_PROJECT_DIR` apontando para ele. Escreva os casos num script de arquivo, porque o próprio guard pode bloquear strings como `git push` na linha de comando:

- com branch `develop`: `git push`, `git reset --hard`, `git branch -d` saem com `exit=2`; `git status` com `exit=0`.
- sem `develop`: os mesmos comandos de git saem com `exit=0`.
- `guard-release.sh`: `fastlane supply` e `./gradlew publish` saem com `exit=2`; `./gradlew assembleDebug` com `exit=0`.

Rode `scripts/verify.sh --dry-run` e confira que ele detecta o `gradlew` do projeto.

Confira que toda skill citada nos agentes está na lista da sessão.

## Passo 6 — Entregar

Mostre: arquivos gravados (caminhos relativos ao repo), tabela `agente | modelo | tools | skills | MCP`, hooks registrados, scripts, stack detectada e lacunas (skill não instalada, MCP não conectado). Avise que:

- agentes e comandos novos aparecem em sessões novas (ou após reiniciar a atual);
- os arquivos de `.claude/` não foram commitados: o usuário decide quando versionar (sugira `chore: setup android sdlc agents`);
- quem clonar o repo precisa ter instaladas as skills citadas (Superpowers, skills oficiais Android e as pessoais) e os MCPs usados, senão o subagente falha ao carregar;
- se existir instalação global de SDLC, ela continua ativa em todos os projetos: recomende remover;
- para atualizar depois de instalar skills ou mudar a stack, rode esta skill de novo no projeto.

## Erros comuns

- **Escrever em `~/.claude`.** Esta skill só escreve em `<repo>/.claude`.
- **Escrever fora de `.claude/`** (`CLAUDE.md`, `AGENTS.md`, código, `build.gradle`).
- **Embutir comandos de build** nos agentes em vez de deixá-los ler `CLAUDE.md`, os manifests e `.claude/scripts/`.
- **Citar skill ou MCP não instalado** ou de stack que o projeto não usa.
- **Dar `brainstorming` ou `subagent-driven-development` a um subagente.**
- **Esquecer `Skill` em `tools`** de um agente que tem skills.
- **Sobrescrever o `settings.json`** em vez de fazer merge.
- **Usar caminho relativo ou `~` no comando do hook**: use `"$CLAUDE_PROJECT_DIR"/.claude/hooks/...`.
- **Deixar o `release-engineer` publicar sem confirmação.** Upload para a Play, Firebase App Distribution e gatilho de pipeline exigem o "sim" do usuário na conversa.
- **Commitar sem o usuário pedir.**
- **Criar outro `SKILL.md` dentro da skill.** Os demais arquivos ficam em `references/`.
