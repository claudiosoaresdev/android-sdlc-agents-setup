# Android SDLC Agents Setup

[![Release](https://img.shields.io/github/v/release/claudiosoaresdev/android-sdlc-agents-setup)](https://github.com/claudiosoaresdev/android-sdlc-agents-setup/releases)
[![Validate](https://github.com/claudiosoaresdev/android-sdlc-agents-setup/actions/workflows/validate.yml/badge.svg)](https://github.com/claudiosoaresdev/android-sdlc-agents-setup/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Skill que instala **no seu projeto Android** uma equipe de agentes de IA para todo o ciclo de desenvolvimento (SDLC): requisitos, arquitetura, UX, plano, implementação, code review, testes, segurança, performance, release e documentação.

> Pensada para o Claude Code: os agentes, comandos e hooks são gravados em `<repo>/.claude/` e ficam versionados. Quem clonar o repositório recebe `/feature`, `/run`, `/test` e os demais comandos sem configurar nada.

## Para que serve

Em vez de pedir tudo para um único agente genérico, você ganha uma equipe com papéis definidos, coordenada por um orquestrador que roda as fases na ordem certa:

1. Brainstorm e especificação com casos de teste (`CT-n`).
2. Arquitetura e UX.
3. Plano de implementação.
4. Implementação tarefa a tarefa, com TDD e review de cada uma.
5. Testes que faltam (unitários, instrumentados e fluxos Maestro).
6. Validação do app no emulador.
7. Revisão final de código, segurança e performance.
8. Merge na `develop`.
9. Release e documentação, só com a sua confirmação.

## O que instala no projeto

| Destino | Conteúdo |
| --- | --- |
| `.claude/agents/` | 12 subagentes (tabela abaixo) |
| `.claude/commands/` | `/feature`, `/brainstorm`, `/plan`, `/review`, `/merge-develop`, `/run`, `/test`, `/release` |
| `.claude/skills/claudiosoaresdev-android-sdlc-orchestrator/` | Orquestrador das fases |
| `.claude/hooks/` | `guard-git.sh` (bloqueia push, reset destrutivo e exclusão de branch no fluxo com `develop`), `guard-release.sh` (bloqueia publicação sem confirmação), `format.sh` (roda `ktlint` se estiver instalado) |
| `.claude/scripts/` | `verify.sh` (build e testes) e `device-smoke.sh` (smoke test em device) |
| `.claude/settings.json` | Registro dos hooks, por merge (não apaga o que já existe) |
| `.claude/.android-sdlc-setup.json` | Manifest com o hash de cada arquivo instalado, para atualizações seguras |

### Equipe

| Agente | Modelo | Papel |
| --- | --- | --- |
| `requirements-analyst` | sonnet | Requisitos, critérios de aceite e rascunho dos casos de teste |
| `architect` | opus | Opções técnicas, módulos, navegação e ADRs em `docs/adr/` |
| `ux-ui` | sonnet | Fluxos, estados, Compose, acessibilidade e copy; valida o app no emulador |
| `planner` | sonnet | Plano em `docs/plans/` |
| `developer` | sonnet | Implementa uma tarefa por vez (TDD, Compose, Gradle) |
| `code-reviewer` | opus | Review de especificação, qualidade e review final |
| `test-writer` | sonnet | Testes unitários, instrumentados e fluxos Maestro |
| `security-reviewer` | opus | Manifest, Intents, permissões, IPC, dados e políticas da Play |
| `performance-reviewer` | opus | Recomposição, ANR, startup, jank e tamanho do APK/AAB |
| `ai-engineer` | opus | Features com IA: on-device (LiteRT, ML Kit), Gemini, agentes e AppFunctions |
| `release-engineer` | sonnet | Build de release, Bitrise, fastlane e tracks da Play (só com confirmação) |
| `docs-writer` | sonnet | README, docs e `CHANGELOG.md` |

### Adaptado à stack do projeto

Antes de gravar, a skill lê `gradle/libs.versions.toml` e os `build.gradle(.kts)` e detecta Compose, Wear OS, Android Auto, TV, XR, Navigation 3, Room, Hilt/Koin, Firebase, Play Billing, CameraX, Media3, LiteRT, ML Kit, Gemini, AppFunctions, Bitrise e fastlane. Cada agente recebe só as skills instaladas no seu agente **e** que batem com essa stack. MCPs (`maestro`, `bitrise`, `figma`, `firebase`) entram só se estiverem conectados.

## Quando usar

- "Configura os agentes Android neste projeto."
- "Faz o setup do SDLC Android."
- "Instalei skills novas, atualiza os agentes."

Ou chame direto: `/android-sdlc-agents-setup`. Rode de novo sempre que mudar a stack ou instalar skills novas.

## Requisitos

- Claude Code (os agentes, comandos e hooks usam o formato dele).
- Projeto Android em um repositório git.
- `bash` e `jq`.
- Recomendado: plugin [Superpowers](https://github.com/obra/superpowers) e as skills oficiais Android. Sem elas, a skill avisa o que falta.

## Instalação

> **Só para Claude Code.** Subagentes, comandos e hooks usam o formato do Claude Code. Em Codex ou Antigravity a skill não tem efeito, por isso não há instalação para eles.

### Como plugin (recomendado)

Dentro do Claude Code:

```text
/plugin marketplace add claudiosoaresdev/android-sdlc-agents-setup
/plugin install android-sdlc-agents-setup@android-sdlc-agents-setup
```

Para atualizar depois: `/plugin marketplace update android-sdlc-agents-setup`.

### Manual

```bash
git clone https://github.com/claudiosoaresdev/android-sdlc-agents-setup.git
ln -s "$(pwd)/android-sdlc-agents-setup/skills/android-sdlc-agents-setup" ~/.claude/skills/android-sdlc-agents-setup
```

Ou com o CLI `skills`: `npx skills add claudiosoaresdev/android-sdlc-agents-setup -g -a claude-code`.

Depois de instalar, abra uma sessão nova do Claude Code dentro do projeto Android e peça "configura os agentes Android neste projeto".

### Dependências que os agentes usam

A skill funciona sem elas, mas cada agente fica mais forte com as skills da sua área. O que não estiver instalado aparece na entrega como recomendação, e nenhum agente cita skill ausente.

| O quê | Para quê | Como instalar |
| --- | --- | --- |
| [Superpowers](https://github.com/obra/superpowers) | Brainstorm, planos, TDD, subagentes, review, verificação | `/plugin marketplace add obra/superpowers-marketplace` e `/plugin install superpowers@superpowers-marketplace` |
| Skills oficiais Android (`android-cli`, `jetpack-compose-performance`, `edge-to-edge`, `r8-analyzer`…) | Conhecimento de plataforma em cada fase | Plugin `android-cli` do Google |
| CLI `android` | `/run`, smoke test e captura de tela | Instruções da skill `android-cli` |
| `jq` | Hooks e instalador | `brew install jq` ou o gerenciador do seu sistema |
| MCPs `maestro`, `bitrise`, `figma`, `firebase` (opcionais) | Fluxos de UI, CI, design e Firebase | Conforme cada servidor; sem eles os agentes usam a CLI |

## Estrutura

```
skills/android-sdlc-agents-setup/
├── SKILL.md                    # passo a passo da instalação
└── references/
    ├── agents/                 # 12 subagentes
    ├── commands/               # 8 comandos
    ├── orchestrator.md         # skill do orquestrador
    ├── hooks/                  # guard-git.sh, guard-release.sh, format.sh
    ├── scripts/                # verify.sh, device-smoke.sh
    └── skills-catalog.md       # quais skills cada agente recebe
skills/android-sdlc-agents-setup/scripts/
├── install.sh                  # instalador determinístico (merge, detecção de edição, manifest)
└── test-hooks.sh               # 68 casos de teste dos hooks
```

## Como a instalação é garantida

- **Instalador determinístico (`install.sh`):** o agente só escreve os blocos de skills; o script copia os arquivos, preenche os placeholders, registra os hooks no `settings.json` por merge e grava um manifest com o hash de cada arquivo.
- **Arquivo editado à mão não é sobrescrito:** o script para (código 2), mostra o `diff` e só segue com `--force` depois do seu ok. Arquivos de uma instalação anterior sem edição são atualizados sozinhos.
- **Hooks testados:** `test-hooks.sh` roda 68 casos (push, reset, exclusão de branch, merge na main, fastlane, Gradle publish, Firebase, adb uninstall, Bitrise) em repositórios temporários. A skill roda esse teste depois de instalar, e o CI do repositório roda junto com os testes do instalador e do `verify.sh`.

## Segurança

- Escreve só em `<repo>/.claude/`. Nunca toca em `~/.claude`, código, Gradle, `CLAUDE.md` ou `AGENTS.md`.
- Arquivos editados à mão não são sobrescritos sem mostrar o diff e perguntar.
- Os hooks bloqueiam `git push`, `reset --hard`, exclusão de branch e publicação na Play até você confirmar.
- Não faz commit: você decide quando versionar (sugestão: `chore: setup android sdlc agents`).

## Skills relacionadas

- [`android-google-play-console-review`](https://github.com/claudiosoaresdev/android-google-play-console-review): revisão do app antes do envio à Play. Usa os agentes do projeto quando esta equipe está instalada.

## Contribuindo

Veja [CONTRIBUTING.md](CONTRIBUTING.md). Mudanças ficam registradas no [CHANGELOG.md](CHANGELOG.md).

## Licença

[MIT](LICENSE) © Claudio Soares
