# Changelog

Todas as mudanças relevantes deste projeto são registradas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto usa [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Unreleased]

## [1.0.0] - 2026-12-13

### Added

- Primeira versão pública. Antes se chamava `claudiosoaresdev-android-sdlc-agents-setup` (uso pessoal).
- Doze subagentes, o orquestrador e oito comandos (`/feature`, `/brainstorm`, `/plan`, `/review`, `/merge-develop`, `/run`, `/test`, `/release`).
- Hooks `guard-git.sh`, `guard-release.sh` e `format.sh`, registrados por merge no `.claude/settings.json` do projeto.
- Scripts `verify.sh` e `device-smoke.sh`.
- Catálogo de skills para escolher só as que batem com a stack do projeto.
- Manifests de plugin e marketplace do Claude Code (`.claude-plugin/`).
- README com instalação no Claude Code, Codex, Antigravity e claude.ai.
- Validação automática da skill no GitHub Actions.

[Unreleased]: https://github.com/claudiosoaresdev/android-sdlc-agents-setup/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/claudiosoaresdev/android-sdlc-agents-setup/releases/tag/v1.0.0
