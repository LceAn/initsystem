# initsystem

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![CI](https://github.com/LceAn/initsystem/actions/workflows/test.yml/badge.svg)](https://github.com/LceAn/initsystem/actions/workflows/test.yml)

[English](README.md) · 简体中文

面向常见 Linux 发行版的初始化脚本，用于安装 Zsh、Oh My Zsh 和一组常用 Zsh 插件。脚本自动检测可用的包管理器与可达镜像源，并把由它管理的内容记录在状态目录中，卸载时只删除脚本自己创建的部分。

如果 `~/.zshrc`、原始备份或创建标记是符号链接，脚本会在写入配置或卸载前停止，保留现有备份。请先核对配置文件的管理方式。

## 登记已有安装与保护后续手改

```bash
bash init_system.sh --status
bash init_system.sh --adopt --dry-run
bash init_system.sh --adopt
bash init_system.sh --unadopt
```

上述操作在本地执行，无需 root、网络或安装软件包。登记已有的 `.oh-my-zsh`，同时为 `.zshrc` 创建权限 0600 的私有快照。重复登记保留首次快照，卸载不会删除登记的外部安装。取消登记将快照移到状态目录下的 `previous.*` 中。请像保护 shell 配置一样保护这个目录。

新安装会额外记录安装后的配置。后续若手工修改、删除或新建配置，卸载会在移除目录前停止。请先备份自己的修改，再对照 `installed.zshrc` 或配置缺失标记处理。没有安装后快照的旧版托管记录沿用原有行为。

## 功能特性

- 安装 Zsh、Oh My Zsh 以及五个插件：`zsh-autosuggestions`、`zsh-completions`、`zsh-syntax-highlighting`、`zsh-history-substring-search`、`zsh-you-should-use`。
- 通过检测到的包管理器补齐 `sudo`、`curl`、`wget`、`git`。
- 自动模式优先使用 GitHub，访问受限时回退到 Gitee 镜像；`--manual` 可手动选择 GitHub、Gitee、阿里云、腾讯云或中科大。
- 基于状态记录的安全卸载：只有本脚本安装的 `.oh-my-zsh` 才会被删除，受管的 `.zshrc` 会被恢复或移除。
- 中英文双语终端输出。

## 支持范围

脚本自动检测 `apt`、`dnf`、`yum`、`pacman`、`zypper` 或 `apk`，并在存在 `/etc/os-release` 时从中读取发行版信息。运行环境需要 root 权限或可用的 `sudo`，并能通过 HTTPS 访问 GitHub 或 Gitee 回退源。

## 使用

高权限脚本执行前应先阅读源码。

```bash
git clone https://github.com/LceAn/initsystem.git
cd initsystem
chmod +x init_system.sh
./init_system.sh help
./init_system.sh install
```

不带参数运行 `./init_system.sh` 会进入交互式菜单（安装 / 卸载 / 退出）。

使用 `--manual`（或 `-m`）手动选择镜像。阿里云、腾讯云和中科大选项不托管 Oh My Zsh 安装器，因此该部分仍使用 Gitee 回退地址。

## 安全卸载边界

1.1 版本会在 `${XDG_STATE_HOME:-$HOME/.local/state}/initsystem` 记录由脚本管理的内容：

- 安装前已有 `.zshrc` 时先备份。
- 原本没有 `.zshrc` 时记录为脚本创建。
- 只有存在本版本安装记录时才删除 `.oh-my-zsh`。
- 没有状态记录时保留现有 `.oh-my-zsh` 和 `.zshrc`。

```bash
./init_system.sh uninstall
```

旧版本安装没有状态记录，需要人工清理。这个限制用于避免误删用户原有配置。

## 安全行为

- Oh My Zsh 安装器先通过 TLS 1.2+ 下载到临时文件，再以 `RUNZSH=no`、`CHSH=no`、`KEEP_ZSHRC=yes` 执行。
- 脚本不会自动修改登录 Shell。
- 日志写入 `log/`，并由 Git 忽略。
- 软件包安装和远程脚本仍会运行高权限或第三方代码，执行前必须复核来源和变更。

## 验证

```bash
bash -n init_system.sh tests/test_uninstall.sh
shellcheck -x init_system.sh tests/test_uninstall.sh
bash tests/test_uninstall.sh
```

自动测试使用临时 HOME，验证受管配置可恢复、无记录配置不会被删除。CI 在每次 push 和 pull request 时运行以上三条命令。

## 项目结构

```
initsystem/
├── init_system.sh           # 安装与卸载脚本
├── tests/test_uninstall.sh  # 状态记录与卸载边界测试
├── .github/workflows/test.yml
├── CHANGELOG.md
├── ROADMAP.md
├── TEST_REPORT.md
└── LICENSE
```

## 文档

- [CHANGELOG.md](CHANGELOG.md) — 更新日志
- [ROADMAP.md](ROADMAP.md) — 未来计划（中英文）
- [TEST_REPORT.md](TEST_REPORT.md) — 最近一次人工测试报告

## 许可证

MIT — 详见 [LICENSE](LICENSE)。
