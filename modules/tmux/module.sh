MODULE_DESC="tmux + shared tmux.conf"
MODULE_OS="macos linux"
MODULE_GUI=0

module_install() {
  have tmux || pkg_install tmux
  link_file "$MODULE_DIR/tmux.conf" "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"
}
