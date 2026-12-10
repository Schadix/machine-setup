#!/usr/bin/env bash
# Shared helpers, sourced by install.sh and every module. Not meant to be executed directly.

DRY_RUN="${DRY_RUN:-0}"
LINKS_ONLY="${LINKS_ONLY:-0}"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d%H%M%S)"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

run() {
  if [ "$DRY_RUN" = 1 ]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

# Sets OS (macos|linux) and PM (brew|apt|dnf|pacman).
detect_platform() {
  case "$(uname -s)" in
    Darwin) OS=macos; PM=brew ;;
    Linux)
      OS=linux
      if have apt-get; then PM=apt
      elif have dnf; then PM=dnf
      elif have pacman; then PM=pacman
      else die "No supported package manager found (need apt, dnf or pacman)."
      fi
      ;;
    *) die "Unsupported OS: $(uname -s). Use macOS or Linux (on Windows: WSL)." ;;
  esac
}

has_display() {
  [ "$OS" = macos ] || [ -n "${DISPLAY:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ]
}

_APT_UPDATED=0

# pkg_install <package>...  (names must be valid for the current $PM)
pkg_install() {
  if [ "$LINKS_ONLY" = 1 ]; then
    return 0
  fi
  case "$PM" in
    brew) have brew || die "Homebrew not found. Install it from https://brew.sh and re-run."
          run brew install "$@" ;;
    apt) if [ "$_APT_UPDATED" = 0 ]; then run $SUDO apt-get update; _APT_UPDATED=1; fi
         run $SUDO apt-get install -y "$@" ;;
    dnf) run $SUDO dnf install -y "$@" ;;
    pacman) run $SUDO pacman -S --needed --noconfirm "$@" ;;
  esac
}

# cask_install <cask>...  (macOS only; skips casks Homebrew already has)
cask_install() {
  if [ "$LINKS_ONLY" = 1 ]; then
    return 0
  fi
  have brew || die "Homebrew not found. Install it from https://brew.sh and re-run."
  local c
  for c in "$@"; do
    if brew list --cask "$c" >/dev/null 2>&1; then
      echo "ok: cask $c already installed"
    else
      run brew install --cask "$c" || warn "could not install cask $c (already installed outside Homebrew?); continuing"
    fi
  done
}

# link_file <source-in-repo> <destination>
# Symlinks source to destination. An existing different file is moved aside, never deleted.
link_file() {
  local src="$1" dest="$2"
  [ -e "$src" ] || die "link_file: missing source $src"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok: $dest already linked"
    return 0
  fi
  run mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    warn "$dest exists; moving to $dest$BACKUP_SUFFIX"
    run mv "$dest" "$dest$BACKUP_SUFFIX"
  fi
  run ln -s "$src" "$dest"
  [ "$DRY_RUN" = 1 ] || echo "linked: $dest -> $src"
}

# ensure_line <file> <marker> <line>
# Appends <line> to <file> once, identified by <marker> (a fixed string present in the line).
ensure_line() {
  local file="$1" marker="$2" line="$3"
  if [ -f "$file" ] && grep -qF -- "$marker" "$file"; then
    echo "ok: $file already references $marker"
    return 0
  fi
  if [ "$DRY_RUN" = 1 ]; then
    printf '[dry-run] append to %s: %s\n' "$file" "$line"
    return 0
  fi
  mkdir -p "$(dirname "$file")"
  printf '\n%s\n' "$line" >> "$file"
  echo "updated: $file"
}
