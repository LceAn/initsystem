#!/usr/bin/env bash
set -euo pipefail

test_root=$(mktemp -d)
trap 'rm -rf -- "$test_root"' EXIT

export HOME="$test_root/home"
export INITSYSTEM_STATE_DIR="$test_root/state"
export INITSYSTEM_LOG_DIR="$test_root/log"
mkdir -p "$HOME" "$INITSYSTEM_STATE_DIR"

# shellcheck source=init_system.sh
source "$(dirname "$0")/../init_system.sh"

printf '%s\n' 'original config' > "$HOME/.zshrc"
recordZshrcState
test "$(cat "$INITSYSTEM_STATE_DIR/zshrc.before-initsystem")" = "original config"

printf '%s\n' 'managed config' > "$HOME/.zshrc"
recordZshrcState
test "$(cat "$INITSYSTEM_STATE_DIR/zshrc.before-initsystem")" = "original config"

mkdir -p "$HOME/.oh-my-zsh"
: > "$INITSYSTEM_STATE_DIR/oh-my-zsh-installed"

uninstallOhMyZsh > /dev/null

test ! -e "$HOME/.oh-my-zsh"
test "$(cat "$HOME/.zshrc")" = "original config"

rm -f -- "$HOME/.zshrc"
recordZshrcState
printf '%s\n' 'script-created config' > "$HOME/.zshrc"
mkdir -p "$HOME/.oh-my-zsh"
: > "$INITSYSTEM_STATE_DIR/oh-my-zsh-installed"

uninstallOhMyZsh > /dev/null

test ! -e "$HOME/.oh-my-zsh"
test ! -e "$HOME/.zshrc"

mkdir -p "$HOME/.oh-my-zsh"
printf '%s\n' 'user config' > "$HOME/.zshrc"
uninstallOhMyZsh > /dev/null

test -d "$HOME/.oh-my-zsh"
test "$(cat "$HOME/.zshrc")" = "user config"

printf '%s\n' '卸载边界测试通过'

# A replacement symlink must never receive an old backup.
recordZshrcState
printf '%s\n' 'private file' > "$test_root/other"
ln -sfn "$test_root/other" "$HOME/.zshrc"
if uninstallOhMyZsh >/dev/null 2>&1; then
  echo "expected a refusal to restore through a symlink" >&2
  exit 1
fi
test "$(cat "$test_root/other")" = "private file"
test -L "$HOME/.zshrc"
test -f "$INITSYSTEM_STATE_DIR/zshrc.before-initsystem"
echo "Symlink protection passed"

test_legacy_adoption() (
  local HOME="$test_root/legacy user" INITSYSTEM_STATE_DIR="$test_root/adoption state"
  export HOME INITSYSTEM_STATE_DIR
  script="$(dirname "$0")/../init_system.sh"
  mkdir -p "$HOME/.oh-my-zsh"
  printf 'my private config\n' > "$HOME/.zshrc"
  bash "$script" --status | grep -q '^ownership=external$'
  bash "$script" --adopt --dry-run
  test ! -e "$INITSYSTEM_STATE_DIR"
  test ! -e "$INITSYSTEM_LOG_DIR"
  bash "$script" --adopt
  snapshot="$INITSYSTEM_STATE_DIR/adopted.zshrc"
  cmp "$snapshot" "$HOME/.zshrc"
  test "$(stat -c %a "$snapshot")" = 600
  bash "$script" --status | grep -q '^config=unchanged$'
  printf 'after adoption\n' > "$HOME/.zshrc"
  bash "$script" --adopt
  test "$(cat "$snapshot")" = "my private config"
  bash "$script" --status | grep -q '^config=modified$'
  # shellcheck source=init_system.sh
  source "$script"
  uninstallOhMyZsh >/dev/null
  test "$(cat "$HOME/.zshrc")" = "after adoption"
  test -d "$HOME/.oh-my-zsh"
  test -f "$snapshot"
  bash "$script" --unadopt
  test ! -e "$snapshot"
  test "$(cat "$INITSYSTEM_STATE_DIR"/previous.*/adopted.zshrc)" = 'my private config'
  bash "$script" --status | grep -q '^ownership=external$'
  test "$(cat "$HOME/.zshrc")" = "after adoption"
  ln -sfn "$test_root/other" "$INITSYSTEM_STATE_DIR/oh-my-zsh-installed"
  if bash "$script" --adopt >/dev/null 2>&1; then exit 1; fi
  if uninstallOhMyZsh >/dev/null 2>&1; then exit 1; fi
  test -d "$HOME/.oh-my-zsh"
)
test_managed_edit() (
  local HOME="$test_root/managed" INITSYSTEM_STATE_DIR="$test_root/managed state"
  export HOME INITSYSTEM_STATE_DIR
  mkdir -p "$HOME/.oh-my-zsh"
  # shellcheck source=init_system.sh
  source "$(dirname "$0")/../init_system.sh"
  printf 'original\n' > "$HOME/.zshrc"
  recordZshrcState
  : > "$OH_MY_ZSH_MARKER"
  if main --adopt >/dev/null 2>&1; then exit 1; fi
  printf 'installed\n' > "$HOME/.zshrc"
  rememberInstalledConfig
  printf 'user edit\n' > "$HOME/.zshrc"
  if uninstallOhMyZsh >/dev/null 2>&1; then exit 1; fi
  test "$(cat "$HOME/.zshrc")" = 'user edit'
  test -f "$ZSHRC_BACKUP" && test -d "$HOME/.oh-my-zsh"
  printf 'installed\n' > "$HOME/.zshrc"
  uninstallOhMyZsh >/dev/null
  test "$(cat "$HOME/.zshrc")" = 'original'
  test ! -d "$HOME/.oh-my-zsh"
)
test_legacy_adoption
test_managed_edit
echo "Legacy adoption, private snapshots and post-install edits passed"

test_user_created_config() (
  local HOME="$test_root/user creates" INITSYSTEM_STATE_DIR="$test_root/created state"
  export HOME INITSYSTEM_STATE_DIR
  mkdir -p "$HOME/.oh-my-zsh"
  # shellcheck source=init_system.sh
  source "$(dirname "$0")/../init_system.sh"
  recordZshrcState
  : > "$OH_MY_ZSH_MARKER"
  rememberInstalledConfig
  echo "created later" > "$HOME/.zshrc"
  if uninstallOhMyZsh >/dev/null 2>&1; then exit 1; fi
  test "$(cat "$HOME/.zshrc")" = "created later"
  test -d "$HOME/.oh-my-zsh"
)
test_user_created_config
