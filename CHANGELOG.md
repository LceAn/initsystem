# Changelog

All notable changes to initsystem are documented here. Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased] - 2026-12-31

### Fixed

- The installer and uninstaller stop before backing up or restoring a symlinked .zshrc. The original backup remains available.

### 新增

- 支持外部安装只读状态、登记预览、私有快照和无损取消登记。新安装在卸载前核对配置变化，保留后续手工编辑。

## [Unreleased] - 2026-08-30

### Added
- Added `CHANGELOG.md` and `ROADMAP.md`; README now links to project documentation.

### Notes
- Documentation-only round; `init_system.sh` behavior unchanged.

## Summary of recent history

- 2026-08-04 `ci: satisfy distro detection shellcheck` — shellcheck cleanups in distro detection.
- 2026-08-04 `safety: preserve user shell configuration` — safer uninstall boundary (state records under `${XDG_STATE_HOME:-$HOME/.local/state}/initsystem`).
- 1.1 — state-record based safe uninstall; `.zshrc` backup before installation.

## [1.1] - 2026-07

- Safe uninstall boundary introduced (see README "Safe uninstall boundary").
