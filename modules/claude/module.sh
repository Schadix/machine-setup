MODULE_DESC="Claude Code settings (status line)"
MODULE_OS="macos linux"
MODULE_GUI=0

module_install() {
  link_file "$MODULE_DIR/settings.json" "$HOME/.claude/settings.json"

  # settings.json uses `bun x ccusage statusline`
  if ! have bun; then
    if [ "$OS" = macos ]; then
      pkg_install oven-sh/bun/bun
    else
      warn "bun not found (needed for the status line). Install: curl -fsSL https://bun.sh/install | bash"
    fi
  fi

  have claude || warn "Claude Code is not installed. See https://docs.claude.com/en/docs/claude-code/setup"
  echo "note: provider keys/env vars belong in ~/.config/machine-setup/local.zsh (see the shell module), never in this repo."
}
