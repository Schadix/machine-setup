MODULE_DESC="zsh: aliases, tool hooks, untracked local.zsh for secrets"
MODULE_OS="macos linux"
MODULE_GUI=0

module_install() {
  have zsh || pkg_install zsh

  local conf="${XDG_CONFIG_HOME:-$HOME/.config}/machine-setup"
  local local_file="$conf/local.zsh"

  # One idempotent line in ~/.zshrc; the existing file is otherwise left alone.
  ensure_line "$HOME/.zshrc" "modules/shell/shared.zsh" \
    "[ -f \"$MODULE_DIR/shared.zsh\" ] && source \"$MODULE_DIR/shared.zsh\"  # machine-setup"

  # Machine-local, untracked file for secrets and per-machine settings.
  if [ -e "$local_file" ]; then
    echo "ok: $local_file exists"
  elif [ "$DRY_RUN" = 1 ]; then
    echo "[dry-run] create $local_file (mode 600)"
  else
    mkdir -p "$conf"
    ( umask 077; cp "$MODULE_DIR/local.zsh.example" "$local_file" )
    echo "created: $local_file (mode 600) - put API keys and machine-specific exports here"
  fi
}
