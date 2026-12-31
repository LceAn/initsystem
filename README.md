# initsystem

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![CI](https://github.com/LceAn/initsystem/actions/workflows/test.yml/badge.svg)](https://github.com/LceAn/initsystem/actions/workflows/test.yml)

English · [简体中文](README.zh-CN.md)

Linux initialization script that installs Zsh, Oh My Zsh and a small set of Zsh plugins across common package managers. It detects the available package manager and a reachable mirror, then records what it manages under a state directory so that uninstall removes only what this script created.

If `~/.zshrc`, its managed backup or the creation marker is a symbolic link, the script stops before writing the configuration or removing the managed installation. Check your dotfile manager before retrying.

## Existing installations and later edits

```bash
bash init_system.sh --status
bash init_system.sh --adopt --dry-run
bash init_system.sh --adopt
bash init_system.sh --unadopt
```

These local operations run without root, network or package changes. Adoption records an existing `.oh-my-zsh` and a private (0600) snapshot of `.zshrc`. Repeating it preserves the original snapshot. Uninstall leaves adopted files alone. Unregistering moves the snapshot into `previous.*` in the state directory. Protect this directory as you would protect your shell configuration.

New managed installations also remember the post-install version. If you subsequently edit, remove or create the configuration, uninstall stops before removing the installation. Back up your current work and reconcile it with `installed.zshrc` or the missing-file marker first. Older managed installations without a post-install snapshot retain their previous behavior.

## Features

- Installs Zsh, Oh My Zsh and five plugins: `zsh-autosuggestions`, `zsh-completions`, `zsh-syntax-highlighting`, `zsh-history-substring-search` and `zsh-you-should-use`.
- Ensures `sudo`, `curl`, `wget` and `git` are available through the detected package manager.
- Automatic mode uses GitHub and falls back to the Gitee mirror when GitHub is unreachable; `--manual` offers GitHub, Gitee, Aliyun, Tencent and USTC.
- State-record based uninstall: `.oh-my-zsh` is deleted only when this script installed it, and a managed `.zshrc` is restored or removed.
- Chinese and English console output.

## Supported systems

The script detects `apt`, `dnf`, `yum`, `pacman`, `zypper`, or `apk`. It reads distribution details from `/etc/os-release` when present. It requires either root or a working `sudo` command and an HTTPS connection to GitHub or the configured Gitee fallback.

## Usage

Review the script before running commands with elevated privileges.

```bash
git clone https://github.com/LceAn/initsystem.git
cd initsystem
chmod +x init_system.sh
./init_system.sh help
./init_system.sh install
```

Running `./init_system.sh` without arguments opens an interactive menu (install, uninstall, exit).

Use `--manual` (or `-m`) to choose a mirror interactively. The Aliyun, Tencent, and USTC choices still use the Gitee copy of the Oh My Zsh installer because those mirrors do not host that installer.

## Safe uninstall boundary

Version 1.1 records files it manages under `${XDG_STATE_HOME:-$HOME/.local/state}/initsystem`:

- Existing `.zshrc` is backed up before installation.
- A newly created `.zshrc` is marked as script-created.
- `.oh-my-zsh` is deleted only when this version recorded its installation.
- Without a state record, uninstall preserves existing `.oh-my-zsh` and `.zshrc`.

```bash
./init_system.sh uninstall
```

Installations made by older versions have no state record and therefore require manual cleanup. This conservative behavior avoids deleting unrelated user configuration.

## Security behavior

- The Oh My Zsh installer is downloaded to a temporary file over HTTPS with TLS 1.2+, then executed with `RUNZSH=no`, `CHSH=no`, and `KEEP_ZSHRC=yes`.
- The script does not automatically change the login shell.
- Logs are written under `log/` and ignored by Git.
- Package installation and remote scripts still execute privileged or third-party code; review URLs and changes before use.

## Validation

```bash
bash -n init_system.sh tests/test_uninstall.sh
shellcheck -x init_system.sh tests/test_uninstall.sh
bash tests/test_uninstall.sh
```

The automated test uses a temporary home directory and verifies both managed restoration and preservation of unmanaged files. CI runs the same three commands on every push and pull request.

## Project structure

```
initsystem/
├── init_system.sh           # Installer and uninstaller
├── tests/test_uninstall.sh  # State and uninstall boundary test
├── .github/workflows/test.yml
├── CHANGELOG.md
├── ROADMAP.md
├── TEST_REPORT.md
└── LICENSE
```

## Documentation

- [CHANGELOG.md](CHANGELOG.md) — changelog
- [ROADMAP.md](ROADMAP.md) — future plans (English and Chinese)
- [TEST_REPORT.md](TEST_REPORT.md) — latest manual test report

## License

MIT — see [LICENSE](LICENSE).
