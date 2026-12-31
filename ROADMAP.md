# Roadmap

> Last updated: 2026-12-31. 中文版计划请参考下方说明。

## Short term

- [x] Inspect, adopt and unregister legacy installations with private snapshots (2026-12-31).
- [x] ShellCheck covers the installer and the boundary tests in CI.

## Mid term

- More mirrors: validate Aliyun/Tencent/USTC paths for the Oh My Zsh installer itself, reducing reliance on the Gitee copy.
- Optional non-interactive mode for cloud-init/user-data usage (`--yes` with explicit component list).

## Long term / ideas

- Optional extra components (starship, fzf, zsh-autosuggestions) behind explicit flags, keeping the default install minimal.

---

## 中文说明（计划摘要）

- [x] 旧安装登记、快照、取消登记及完整 ShellCheck 已完成。
- 中期：镜像源优化，减少对 Gitee 备用安装器的依赖；提供面向 cloud-init 的非交互模式。
- 长期：可选组件（starship、fzf、zsh 插件），默认保持最小安装。
