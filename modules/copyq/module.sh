MODULE_DESC="CopyQ clipboard manager (autostart + optional commands)"
MODULE_OS="linux"
MODULE_GUI=1

module_install() {
  have copyq || pkg_install copyq

  local autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/copyq.desktop"
  if [ -e "$autostart" ]; then
    echo "ok: $autostart exists"
  elif [ "$DRY_RUN" = 1 ]; then
    echo "[dry-run] write $autostart"
  else
    mkdir -p "$(dirname "$autostart")"
    cat > "$autostart" <<'EOF'
[Desktop Entry]
Type=Application
Name=CopyQ
Exec=copyq
Icon=copyq
X-GNOME-Autostart-enabled=true
EOF
    echo "wrote: $autostart"
  fi

  # CopyQ rewrites its own files, so commands are copied (not linked) and never overwritten.
  local commands="$MODULE_DIR/copyq-commands.ini"
  local dest="${XDG_CONFIG_HOME:-$HOME/.config}/copyq/copyq-commands.ini"
  if [ ! -f "$commands" ]; then
    echo "note: no $commands to import (export one from CopyQ: File > Commands > Save)"
  elif [ -e "$dest" ]; then
    warn "$dest exists; not overwriting"
  else
    run mkdir -p "$(dirname "$dest")"
    run cp "$commands" "$dest"
  fi

  if [ "${XDG_SESSION_TYPE:-}" = wayland ]; then
    warn "CopyQ on Wayland may not see clipboard changes (GNOME). Run it under XWayland: QT_QPA_PLATFORM=xcb copyq"
  fi
}
