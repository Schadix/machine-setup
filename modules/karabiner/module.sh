MODULE_DESC="Karabiner-Elements: caps_lock->escape, option+a/o/u -> umlauts"
MODULE_OS="macos"
MODULE_GUI=1

module_install() {
  if [ ! -d "/Applications/Karabiner-Elements.app" ]; then
    cask_install karabiner-elements
  fi
  link_file "$MODULE_DIR/karabiner.json" "${XDG_CONFIG_HOME:-$HOME/.config}/karabiner/karabiner.json"
  echo "note: grant Karabiner-Elements the required permissions in System Settings on first run."
}
