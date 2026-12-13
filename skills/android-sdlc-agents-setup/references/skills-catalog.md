# Catálogo de skills e MCPs por agente

Fonte para resolver `{{SKILLS_<AGENTE>}}`. Os agentes são **do projeto atual**: o bloco leva as skills "Sempre" e só as skills de stack que batem com o projeto (detectado no passo 1). Inclua só o que estiver instalado. Formato (em inglês):

```markdown
- `<skill>` — always: <when to load it>
- `<skill>` — <when to load it>                     # stack que bate com o projeto: sem condição de stack
- `<skill>` — if the task touches <x>: <when>       # condição só quando depende da tarefa
- (mode 1) `<skill>` — <when>                       # ux-ui: (mode 1)/(mode 2); code-reviewer: (mode quality)/(mode final)
- MCP `<servidor>` (tools `mcp__<servidor>__*`) — <when>, if connected
```

Agrupe as "Sempre" primeiro e as de stack depois. Agente sem nenhuma skill instalada: bloco `- none installed` (mantenha `Skill` em `tools`, exceto no `requirements-analyst`).

## Orquestrador (skill `claudiosoaresdev-android-sdlc-orchestrator`, não é subagente)

| Skill | Quando |
| --- | --- |
| `superpowers:brainstorming` | Fase 2, conduz o diálogo com o usuário. Inclui o Visual Companion para mockups. |
| `superpowers:dispatching-parallel-agents` | Fase 2 (consultas em paralelo) e fase 7 (revisões em paralelo). |
| `superpowers:subagent-driven-development` | Fase 4, uma tarefa por vez. |
| `superpowers:requesting-code-review` | Fase 7. |
| `superpowers:receiving-code-review` | Avaliar achados antes de mandar ao `developer`. |
| `superpowers:verification-before-completion` | Aceitar cada entrega e fase 8. |
| `superpowers:systematic-debugging` | Qualquer falha inesperada. |
| `android-cli` | Rodar, inspecionar e pesquisar a documentação oficial (`android docs search`). |

## requirements-analyst

Sem ferramenta `Skill` (só leitura, consultor do brainstorming). Bloco: `- none (the orchestrator runs superpowers:brainstorming)`.

## architect

| Skill | Condição |
| --- | --- |
| `android-cli` | Sempre (`android docs search` para confirmar APIs atuais). |
| `navigation-3` | Sempre que houver navegação entre telas. |
| `adaptive` | Sempre que o app roda em telas de tamanhos variados (phone, tablet, dobrável, desktop). |
| `appfunctions` | Se a feature expõe ações para agentes ou assistentes. |
| `claude-api` | Se a feature usa a API da Claude. |
| `engage-sdk-integration` | Se o app publica no Play Engage. |
| MCP `firebase` (tools `mcp__plugin_firebase_firebase__*`) | Se o projeto usa Firebase: consultar a arquitetura de backend e SDK. |

Sem nenhuma condição batendo: bloco `- none for this stack`, mas mantenha `Skill` em `tools`.

## ux-ui

| Skill | Modo | Condição |
| --- | --- | --- |
| `frontend-design` | 1 | Sempre que houver UI. |
| `design:ux-copy` | 1 | Sempre que houver UI. |
| `design:design-critique` | 1 | Sempre que houver UI (autocrítica antes de entregar). |
| `android-accessibility` | 1 e 2 | Sempre que houver UI Android. |
| `edge-to-edge` | 1 | Compose com barras do sistema, teclado ou telas sem margem. |
| `adaptive` | 1 | Telas que variam de tamanho ou usam mouse e teclado. |
| `wear-compose-m3` | 1 | Wear OS. |
| `display-glasses-with-jetpack-compose-glimmer` | 1 | Óculos com display (XR). |
| `android-for-cars-parked-apps` | 1 | Android Auto ou Automotive. |
| `leanback-to-compose-tv-migration` | 1 | TV (Leanback ou Compose TV). |
| `migrate-xml-views-to-jetpack-compose` | 1 | Telas em XML a migrar. |
| `design:accessibility-review` | 2 | Sempre que houver UI. |
| `superpowers:verification-before-completion` | 2 | Sempre. |
| MCP `figma` (tools `mcp__figma__*`) | 1 | Se houver link ou arquivo do Figma no pedido. |

Projeto sem UI: o orquestrador não chama o `ux-ui`.

## planner

| Skill | Condição |
| --- | --- |
| `superpowers:writing-plans` | Sempre. |

## developer

| Skill | Condição |
| --- | --- |
| `superpowers:test-driven-development` | Sempre. |
| `superpowers:systematic-debugging` | Sempre. |
| `superpowers:verification-before-completion` | Sempre. |
| `superpowers:receiving-code-review` | Sempre (correção de achados). |
| `android-cli` | Sempre (`android run`, `android layout`, `android screen`, `android docs`). |
| `jetpack-compose-performance` | Projeto com Compose. |
| `navigation-3` | Projeto com navegação entre telas. |
| `edge-to-edge` | Projeto com Compose e telas full-screen. |
| `adaptive` | Projeto com telas de tamanhos variados. |
| `testing-setup` | Sempre que criar a infraestrutura de testes. |
| `migrate-xml-views-to-jetpack-compose` | Projeto com XML a migrar. |
| `navigation-event` | Projeto com gestos de voltar customizados. |
| `camerax` | Feature de câmera. |
| `media3-cast-integration` | Feature de Cast ou Media3. |
| `ml-kit-genai-prompt-api`, `mlkit-agent-api` | Feature com Gemini Nano (on-device). |
| `litert-runtime`, `litert-lm` | Feature com modelos LiteRT ou LLM no aparelho. |
| `appfunctions` | Feature exposta a agentes e assistentes. |
| `wear-compose-m3`, `wear-widgets` | Wear OS. |
| `glance-appwidget-updates-and-memory`, `glance-canonical-layouts` | Widgets de tela inicial. |
| `ink-app-builder`, `ink-custom-brush-builder` | Desenho com tinta (stylus). |
| `play-billing-library-version-upgrade` | Compras no app. |
| `verified-email`, `restore-credentials` | Login com Credential Manager. |
| `agp-9-upgrade` | Migração para AGP 9. |
| MCP `firebase` (tools `mcp__plugin_firebase_firebase__*`) | Se o projeto usa Firebase. |

## code-reviewer

| Skill | Modo | Condição |
| --- | --- | --- |
| `superpowers:verification-before-completion` | `final` | Sempre. |
| `jetpack-compose-performance` | `quality`/`final` | Projeto com Compose. |
| `android-accessibility` | `quality`/`final` | Diff com UI. |
| `navigation-3` | `quality`/`final` | Diff que mexe em navegação. |
| `android-intent-security` | `final` | Diff que mexe em componentes ou Intents. |
| `android-permissions-security` | `final` | Diff que mexe em permissões. |
| `r8-analyzer` | `final` | Diff que mexe em build, R8 ou regras de keep. |

## test-writer

| Skill | Condição |
| --- | --- |
| `superpowers:test-driven-development` | Sempre (ler `testing-anti-patterns.md`). |
| `superpowers:verification-before-completion` | Sempre. |
| `superpowers:systematic-debugging` | Sempre. |
| `testing-setup` | Sempre que faltar infraestrutura de teste. |
| `android-cli` | Sempre (`android layout` e `android screen` para checar a UI). |
| MCP `maestro` (tools `mcp__maestro__*`) | Se conectado: explorar a tela e salvar o fluxo. Senão, use `maestro test` via Bash. |

## security-reviewer

| Skill | Condição |
| --- | --- |
| `owasp-security` | Sempre. |
| `android-intent-security` | Sempre que houver componentes exportados ou Intents. |
| `android-permissions-security` | Sempre que houver permissões ou IPC. |
| `play-policy-insights` | Sempre que a feature tocar dados de usuário ou políticas da Play. |
| `verified-email`, `restore-credentials` | Login ou credenciais. |
| `anthropic-skills:pagarme-nestjs` | Pagamentos com Pagar.me no backend. |

## performance-reviewer

| Skill | Condição |
| --- | --- |
| `android-profiler` | Sempre que houver trace, jank ou memória para analisar. |
| `jetpack-compose-performance` | Projeto com Compose. |
| `anr-audit-and-fix` | Sempre que houver risco de ANR ou trabalho na main thread. |
| `r8-analyzer` | Mudança de tamanho do APK/AAB ou de regras de keep. |
| `superpowers:systematic-debugging` | Sempre. |

## ai-engineer

| Skill | Condição |
| --- | --- |
| `ml-kit-genai-prompt-api` | Gemini Nano via ML Kit Prompt API. |
| `mlkit-agent-api` | Agentes on-device com AgentSession e tool calling. |
| `litert-runtime` | Modelos `.tflite` (visão, áudio, embeddings). |
| `litert-lm` | LLM aberto em `.litertlm` no aparelho. |
| `appfunctions` | Ações expostas a agentes. |
| `claude-api` | Chamadas à API da Claude. |
| `superpowers:verification-before-completion` | Sempre. |
| MCP `firebase` (tools `mcp__plugin_firebase_firebase__*`) | Se a IA roda via Firebase AI Logic: consultar a documentação e a config do SDK. |

## release-engineer

| Skill | Condição |
| --- | --- |
| `agp-9-upgrade` | Migração para AGP 9. |
| `play-billing-library-version-upgrade` | Atualização da Play Billing Library. |
| `play-policy-insights` | Sempre antes de publicar. |
| `r8-analyzer` | Sempre antes de publicar. |
| `superpowers:verification-before-completion` | Sempre. |
| MCP `bitrise` (tools `mcp__bitrise__*`) | Se o projeto usa Bitrise: ler status e disparar workflow, só com confirmação. |
| MCP `firebase` (tools `mcp__plugin_firebase_firebase__*`) | Se o projeto usa Firebase App Distribution, só com confirmação. |

## docs-writer

| Skill | Condição |
| --- | --- |
| `changelog` | Sempre. Se só existir `anthropic-skills:changelog`, use essa. |
| `superpowers:verification-before-completion` | Sempre. |

## Stacks sem entrada

Projeto Android sem nenhuma das tecnologias listadas acima: o resultado é Superpowers + `android-cli` + gerais (`owasp-security`, `changelog`). Está correto. Não force skills de outra stack. Na entrega, sugira procurar skills com `find-skills` ou o `android skills find <palavra>`.

## Recomendadas se faltarem

Se uma skill marcada "Sempre" não estiver instalada, liste-a na entrega como recomendação. Superpowers vem do plugin `superpowers`; as oficiais Android vêm do `android skills add --all`; `owasp-security`, `frontend-design`, `android-accessibility` e `changelog` são pessoais em `~/.claude/skills`.
