# Changelog

Todas as mudanças relevantes deste projeto são registradas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto usa [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Unreleased]

## [1.1.0] - 2026-12-13

### Added

- `scripts/test-hooks.sh` com 68 casos dos hooks, usado no passo de verificação da skill e no CI, além de testes do instalador e do `verify.sh`.
- `scripts/install.sh`: instalação determinística com merge do `settings.json`, detecção de arquivos editados à mão (sai com 2 e mostra o diff), atualização segura por manifest de hashes e `--dry-run`.

### Fixed

- `guard-release.sh`: bloqueia `gradle publish` e `gradlew publishBundle` (sem `./`), que passavam, e libera `publishToMavenLocal`.

### Changed

- Documentado que a skill é só para Claude Code (sem instalação para Codex e Antigravity) e o motivo dos agentes em inglês.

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

[Unreleased]: https://github.com/claudiosoaresdev/android-sdlc-agents-setup/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/claudiosoaresdev/android-sdlc-agents-setup/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/claudiosoaresdev/android-sdlc-agents-setup/releases/tag/v1.0.0
