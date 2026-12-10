#!/usr/bin/env bash
# machine-setup: install the tools I use and link their configs.
#
#   curl -fsSL https://raw.githubusercontent.com/Schadix/machine-setup/main/install.sh | bash
#   ./install.sh tmux claude        # only some modules
#   ./install.sh --list             # show modules
#   ./install.sh --dry-run          # print actions, change nothing
#   ./install.sh --links-only       # symlink configs, do not install packages
set -euo pipefail

REPO_URL="https://github.com/Schadix/machine-setup.git"

usage() {
  cat <<EOF
Usage: install.sh [options] [module...]

  --list        list modules and exit
  --dry-run     print actions without changing anything
  --links-only  only link/write configs; do not install packages
  -h, --help    show this help

Without module names, every module that fits this OS (and, on Linux, this
session: GUI modules need a display) is installed.
EOF
}

# Bootstrap when piped from curl: clone, then re-run from the checkout.
# Configs are symlinked into the checkout, so it needs a stable location.
if [ -z "${BASH_SOURCE[0]:-}" ] || [ ! -f "${BASH_SOURCE[0]}" ]; then
  target="${MACHINE_SETUP_DIR:-$HOME/.local/share/machine-setup}"
  command -v git >/dev/null 2>&1 || { echo "error: git is required to bootstrap." >&2; exit 1; }
  if [ -d "$target/.git" ]; then
    git -C "$target" pull --ff-only
  else
    git clone "$REPO_URL" "$target"
  fi
  exec bash "$target/install.sh" "$@"
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
export MS_ROOT="$ROOT"
# shellcheck source=lib/common.sh
. "$ROOT/lib/common.sh"

LIST=0
SELECTED=()
for arg in "$@"; do
  case "$arg" in
    --list) LIST=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --links-only) LINKS_ONLY=1 ;;
    -h | --help) usage; exit 0 ;;
    -*) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
    *) SELECTED+=("$arg") ;;
  esac
done
export DRY_RUN LINKS_ONLY

detect_platform

# Each modules/<name>/module.sh sets MODULE_DESC, MODULE_OS ("macos linux"), MODULE_GUI (0|1)
# and defines module_install(). Metadata is read in a subshell so modules don't leak into each other.
module_meta() { # <name> <var>
  ( MODULE_GUI=0; MODULE_OS="macos linux"; MODULE_DESC=""
    # shellcheck disable=SC1090
    . "$ROOT/modules/$1/module.sh"; printf '%s' "${!2}" )
}

ALL=()
for dir in "$ROOT"/modules/*/; do
  ALL+=("$(basename "$dir")")
done

if [ "$LIST" = 1 ]; then
  printf '%-10s %-14s %s\n' MODULE OS DESCRIPTION
  for m in "${ALL[@]}"; do
    printf '%-10s %-14s %s\n' "$m" "$(module_meta "$m" MODULE_OS)" "$(module_meta "$m" MODULE_DESC)"
  done
  exit 0
fi

if [ "${#SELECTED[@]}" -eq 0 ]; then
  for m in "${ALL[@]}"; do
    case " $(module_meta "$m" MODULE_OS) " in *" $OS "*) ;; *) continue ;; esac
    if [ "$(module_meta "$m" MODULE_GUI)" = 1 ] && ! has_display; then
      echo "skip: $m (needs a graphical session)"
      continue
    fi
    SELECTED+=("$m")
  done
else
  for m in "${SELECTED[@]}"; do
    [ -f "$ROOT/modules/$m/module.sh" ] || die "Unknown module: $m (see --list)"
  done
fi

info "Platform: $OS ($PM)"
[ "$DRY_RUN" = 1 ] && echo "(dry-run: nothing will be changed)"
[ "$LINKS_ONLY" = 1 ] && echo "(links-only: packages will not be installed)"

FAILED=()
for m in "${SELECTED[@]}"; do
  case " $(module_meta "$m" MODULE_OS) " in
    *" $OS "*) ;;
    *) warn "$m does not support $OS; skipping"; continue ;;
  esac
  info "Module: $m"
  if ! (
    MODULE_DIR="$ROOT/modules/$m"
    # shellcheck disable=SC1091
    . "$MODULE_DIR/module.sh"
    module_install
  ); then
    warn "Module $m failed"
    FAILED+=("$m")
  fi
done

if [ "${#FAILED[@]}" -gt 0 ]; then
  die "Failed modules: ${FAILED[*]}"
fi
info "Done."
