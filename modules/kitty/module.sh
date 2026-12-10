MODULE_DESC="kitty terminal, Fira Code font, config + theme"
MODULE_OS="macos linux"
MODULE_GUI=1

module_install() {
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/kitty"

  if ! have kitty && [ ! -d /Applications/kitty.app ]; then
    case "$PM" in
      brew) cask_install kitty ;;
      *) pkg_install kitty ;;
    esac
  fi

  case "$PM" in
    brew) cask_install font-fira-code ;;
    apt) pkg_install fonts-firacode ;;
    dnf) pkg_install fira-code-fonts ;;
    pacman) pkg_install ttf-fira-code ;;
  esac

  link_file "$MODULE_DIR/kitty.conf" "$dir/kitty.conf"
  link_file "$MODULE_DIR/theme.conf" "$dir/theme.conf"
  link_file "$MODULE_DIR/reload_kitten.py" "$dir/reload_kitten.py"
  link_file "$MODULE_DIR/pager.$OS.conf" "$dir/pager.conf"
}
