MODULE_DESC="kitty terminal, Fira Code font, config + theme"
MODULE_OS="macos linux"
MODULE_GUI=1

module_install() {
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/kitty"

  case "$PM" in
    brew) cask_install kitty font-fira-code ;;
    apt) have kitty || pkg_install kitty; pkg_install fonts-firacode ;;
    dnf) have kitty || pkg_install kitty; pkg_install fira-code-fonts ;;
    pacman) have kitty || pkg_install kitty; pkg_install ttf-fira-code ;;
  esac

  # scrollback_pager in kitty.conf uses nvim
  have nvim || pkg_install neovim

  link_file "$MODULE_DIR/kitty.conf" "$dir/kitty.conf"
  link_file "$MODULE_DIR/theme.conf" "$dir/theme.conf"
  link_file "$MODULE_DIR/reload_kitten.py" "$dir/reload_kitten.py"
}
