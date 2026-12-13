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

A skill fica em [`skills/android-sdlc-agents-setup/`](skills/android-sdlc-agents-setup). Escolha o jeito que combina com o seu agente.

### Claude Code: como plugin (recomendado)

Dentro do Claude Code:

```text
/plugin marketplace add claudiosoaresdev/android-sdlc-agents-setup
/plugin install android-sdlc-agents-setup@android-sdlc-agents-setup
```

Para atualizar depois: `/plugin marketplace update android-sdlc-agents-setup`.

### Qualquer agente: com o CLI `skills`

O [CLI `skills`](https://github.com/vercel-labs/skills) copia a skill para a pasta certa de cada agente:

```bash
npx skills add claudiosoaresdev/android-sdlc-agents-setup                    # pergunta em quais agentes instalar
npx skills add claudiosoaresdev/android-sdlc-agents-setup -g -a claude-code  # global, só no Claude Code
npx skills add claudiosoaresdev/android-sdlc-agents-setup -g -a codex        # global, só no Codex
npx skills add claudiosoaresdev/android-sdlc-agents-setup -g -a antigravity  # global, só no Antigravity
```

### Manual (clone e copie a pasta)

```bash
git clone https://github.com/claudiosoaresdev/android-sdlc-agents-setup.git
```

Depois copie (ou crie um link simbólico de) `skills/android-sdlc-agents-setup` para a pasta de skills do agente:

| Agente | Global (todos os projetos) | Só no projeto |
| --- | --- | --- |
| Claude Code | `~/.claude/skills/android-sdlc-agents-setup/` | `.claude/skills/android-sdlc-agents-setup/` |
| Codex | `~/.codex/skills/android-sdlc-agents-setup/` | `.agents/skills/android-sdlc-agents-setup/` |
| Antigravity | `~/.gemini/config/skills/android-sdlc-agents-setup/` | `.agents/skills/android-sdlc-agents-setup/` |

Exemplo para o Claude Code, com link simbólico (um `git pull` no clone atualiza a skill):

```bash
ln -s "$(pwd)/android-sdlc-agents-setup/skills/android-sdlc-agents-setup" ~/.claude/skills/android-sdlc-agents-setup
```

As pastas do Codex e do Antigravity mudaram entre versões. Se a skill não aparecer, confira a documentação do [Codex](https://developers.openai.com/codex/skills) e do [Antigravity](https://antigravity.google/docs/skills).

### claude.ai (web e app)

Compacte a pasta `skills/android-sdlc-agents-setup` em `.zip` e envie em **Configurações → Capabilities → Skills**. Scripts que rodam no seu terminal só funcionam em agentes com acesso ao seu computador (Claude Code, Codex, Antigravity).

Depois de instalar, abra uma sessão nova para o agente carregar a skill.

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
```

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
