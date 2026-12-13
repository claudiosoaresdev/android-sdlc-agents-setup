---
name: "android-sdlc-agents-setup"
description: Instala, reinstala ou atualiza no projeto Android atual (em .claude do repositório, versionado) uma equipe de agentes do Claude Code para o SDLC - orquestrador e 12 subagentes (requisitos, arquitetura, UX, plano, código, review, testes, segurança, performance, IA, release, docs) - com os comandos /feature /brainstorm /plan /review /merge-develop /run /test /release, hooks que bloqueiam push e publicação, e scripts de verificação e smoke test. Escolhe as skills de cada agente pela stack do projeto. Só para Claude Code. Use quando o usuário pedir "configurar agentes Android no projeto", "setup do SDLC Android", "atualizar os agentes depois de instalar skills", ou rodar /android-sdlc-agents-setup.
license: MIT
metadata:
  author: claudiosoaresdev
  version: "1.1.0"
---

# android-sdlc-agents-setup

Instala **no projeto Android atual**, em `<repo>/.claude`, uma equipe de agentes do **Claude Code** pensada para Android com IA. Subagentes, comandos e hooks usam o formato do Claude Code: em outros agentes (Codex, Antigravity) esta skill não se aplica; avise o usuário e pare. Os arquivos ficam versionados no repositório: quem clonar o repo recebe `/feature`, `/run`, `/test` e os demais comandos sem configuração própria.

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
| `scripts/install.sh` | Instalador: copia, preenche placeholders, registra hooks por merge, detecta arquivos editados à mão |
| `scripts/test-hooks.sh` | 68 casos de teste dos hooks num repositório temporário |

`<skill>` abaixo é a pasta desta skill (onde está este `SKILL.md`).

**Idioma:** este `SKILL.md` fala com você em português; os agentes, comandos e o orquestrador estão em inglês de propósito, porque são prompts para o modelo e ficam mais precisos assim. Todos instruem a responder ao usuário e a escrever commits no idioma do projeto (português por padrão).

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
| `<repo>/.claude/settings.json` (registro dos hooks) | merge feito pelo `install.sh` (passo 3) |

**Nunca escreva em `~/.claude`.** Tudo vai para o `.claude/` do projeto. Não mexa em `CLAUDE.md`, `AGENTS.md`, código ou arquivos fora de `.claude/`. Os agentes não embutem comandos de build: leem `CLAUDE.md`/`AGENTS.md` e, se não houver, derivam os comandos do `build.gradle(.kts)`, do `gradlew` e dos scripts em `.claude/scripts/`.

Os arquivos em `references/` são a fonte da verdade e quem os grava é o `scripts/install.sh`. Você só escreve os blocos de skills (passo 2). Não reescreva nem copie os agentes à mão.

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

## Passo 2 — Escrever os blocos de skills

Crie uma pasta temporária fora do projeto (o scratchpad da sessão) com **um arquivo por placeholder**: `SKILLS_AI_ENGINEER.md`, `SKILLS_ARCHITECT.md`, `SKILLS_CODE_REVIEWER.md`, `SKILLS_DEVELOPER.md`, `SKILLS_DOCS_WRITER.md`, `SKILLS_ORCHESTRATOR.md`, `SKILLS_PERFORMANCE_REVIEWER.md`, `SKILLS_PLANNER.md`, `SKILLS_RELEASE_ENGINEER.md`, `SKILLS_SECURITY_REVIEWER.md`, `SKILLS_TEST_WRITER.md` e `SKILLS_UX_UI.md`. Cada arquivo é o bloco em Markdown, no formato de `references/skills-catalog.md`:

1. Só skills instaladas, com o nome exato da lista da sessão (com prefixo de plugin, ex. `superpowers:writing-plans`).
2. As skills "Sempre" e **só as de stack que batem com o projeto** (passo 1). Escreva-as sem condição de stack; mantenha a condição só quando depende da tarefa.
3. Stack prevista mas sem skill instalada (ex.: o usuário vai usar Wear OS e `wear-compose-m3` não existe): pergunte se segue sem ela.
4. Skills interativas ou que despacham subagentes (`brainstorming`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`, `writing-skills`) só entram em `SKILLS_ORCHESTRATOR.md`.
5. MCPs: cite o servidor e as tools só se ele estiver conectado. Use os nomes que aparecem em `ToolSearch`, nunca invente.
6. Agente sem nenhuma skill instalada: bloco `- none installed`.

O `requirements-analyst` não tem placeholder nem ferramenta `Skill`.

## Passo 3 — Instalar com o script

Primeiro veja o que vai acontecer, sem gravar:

```bash
bash "<skill>/scripts/install.sh" "$(git rev-parse --show-toplevel)" --skills <pasta-dos-blocos> --dry-run
```

Depois instale (mesmo comando, sem `--dry-run`). O script:

- monta tudo num diretório temporário, troca cada linha `{{SKILLS_X}}` pelo bloco e recusa se faltar bloco ou sobrar placeholder;
- confere a sintaxe de todos os `.sh` e aplica `chmod +x`;
- compara com o que já existe: arquivos novos e de instalações anteriores sem edição são gravados; **arquivos editados à mão** fazem o script sair com código 2 sem gravar nada, listando o `diff` de cada um;
- registra os três hooks no `<repo>/.claude/settings.json` **por merge** (preserva as outras chaves e não duplica hooks);
- grava `.claude/.android-sdlc-setup.json` com o hash de cada arquivo, para a próxima atualização saber o que foi editado.

Saída 2 (arquivos editados): mostre os `diff` ao usuário e só rode com `--force` se ele aprovar.

Os hooks de git só agem em repositórios com branch `develop` local. O de release age sempre, porque publicar não depende do fluxo. O `format.sh` só usa o `ktlint` já instalado; nunca instala nada.

## Passo 4 — Verificar

```bash
root=$(git rev-parse --show-toplevel)
bash "<skill>/scripts/test-hooks.sh" "$root/.claude/hooks"      # 68 casos, num repositório temporário
bash "$root/.claude/scripts/verify.sh" --dry-run                 # mostra as tarefas Gradle que vai rodar
for f in "$root"/.claude/agents/*.md; do head -6 "$f" | grep -E '^(name|model|tools):'; done
```

- `test-hooks.sh` tem de terminar com `0 falha(s)`. Ele cria repositórios temporários, então os guards não bloqueiam o próprio teste.
- `verify.sh --dry-run` tem de achar o `./gradlew` e listar `test…UnitTest`, `lint…` e `assemble…` (e `spotlessCheck` ou `ktlintCheck` se o projeto declarar).
- Confira que toda skill citada nos agentes está na lista da sessão.

## Passo 5 — Entregar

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
- **Copiar os arquivos à mão** em vez de usar o `install.sh` (perde a detecção de edição e o merge do `settings.json`).
- **Rodar com `--force` sem mostrar o diff** ao usuário.
- **Usar caminho relativo ou `~` no comando do hook**: use `"$CLAUDE_PROJECT_DIR"/.claude/hooks/...`.
- **Deixar o `release-engineer` publicar sem confirmação.** Upload para a Play, Firebase App Distribution e gatilho de pipeline exigem o "sim" do usuário na conversa.
- **Commitar sem o usuário pedir.**
- **Criar outro `SKILL.md` dentro da skill.** Os demais arquivos ficam em `references/`.
