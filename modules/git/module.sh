MODULE_DESC="git: shared settings via include (identity stays local)"
MODULE_OS="macos linux"
MODULE_GUI=0

module_install() {
  have git || pkg_install git
  have git-lfs || pkg_install git-lfs

  local inc="$MODULE_DIR/gitconfig"
  if git config --global --get-all include.path 2>/dev/null | grep -qxF "$inc"; then
    echo "ok: ~/.gitconfig already includes $inc"
  else
    run git config --global --add include.path "$inc"
  fi

  if [ -z "$(git config --global user.email || true)" ]; then
    warn "No git identity set. Use a private address, e.g.:"
    echo '  git config --global user.name  "Your Name"'
    echo '  git config --global user.email "<id>+<login>@users.noreply.github.com"'
  fi
}
