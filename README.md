# machine-setup

Installs the tools I use on a new (or rebuilt) machine and links their configs. macOS (Homebrew), Debian/Ubuntu, Fedora and Arch.
Companion to [nvim-config](https://github.com/Schadix/nvim-config).

```sh
curl -fsSL https://raw.githubusercontent.com/Schadix/machine-setup/main/install.sh | bash
```

That clones the repo to `~/.local/share/machine-setup` (set `MACHINE_SETUP_DIR` to change it) and installs every module that fits the OS.
On Linux, GUI modules (kitty, CopyQ) are skipped when there is no graphical session.
Read the scripts first if you like: `install.sh`, `lib/common.sh`, `modules/*/module.sh`.

```sh
./install.sh --list                 # show modules
./install.sh tmux claude            # only these modules
./install.sh --dry-run              # print what would happen
./install.sh --links-only           # link configs, install no packages
```

Re-running is safe. Existing files are moved to `<file>.bak.<timestamp>`, never deleted, and already-linked files are left alone.

## Modules

| Module | OS | What it does |
|--------|----|--------------|
| `shell` | macOS, Linux | Adds one `source` line to `~/.zshrc` for aliases and guarded hooks (pyenv, nvm, mise, direnv, fzf, terraform completion). Creates the untracked `~/.config/machine-setup/local.zsh` (mode 600) for secrets. |
| `git` | macOS, Linux | Installs git + git-lfs and includes `modules/git/gitconfig` from `~/.gitconfig`. Identity is **not** set; it prints a hint. |
| `tmux` | macOS, Linux | Installs tmux, links `~/.config/tmux/tmux.conf` (mouse, vi keys, truecolor, splits keep cwd, `prefix r` reloads). tmux >= 3.1. |
| `claude` | macOS, Linux | Links `~/.claude/settings.json` (status line via `bun x ccusage`). Installs bun on macOS. |
| `kitty` | macOS, Linux | Installs kitty and Fira Code, links config, theme and a per-OS scrollback pager. |
| `karabiner` | macOS | Installs Karabiner-Elements, links `karabiner.json` (caps lock = escape, option+a/o/u = umlauts). |
| `copyq` | Linux | Installs CopyQ, adds an autostart entry, imports `modules/copyq/copyq-commands.ini` if present. |

## Secrets

This repo is public. Nothing secret is tracked:

- API keys and per-machine exports go in `~/.config/machine-setup/local.zsh` (see `modules/shell/local.zsh.example`).
- Git identity is set per machine, ideally with the GitHub noreply address.
- Never track `~/.claude.json`, `~/.claude/history.jsonl`, shell history or `.env` files.

Enable the pre-commit guard that blocks likely secrets (run once after cloning):

```sh
git config core.hooksPath .githooks
```

## Adding a module

Create `modules/<name>/module.sh`:

```sh
MODULE_DESC="what it does"
MODULE_OS="macos linux"   # where it applies
MODULE_GUI=0              # 1 = needs a display on Linux
module_install() {
  have foo || pkg_install foo
  link_file "$MODULE_DIR/foo.conf" "$HOME/.config/foo/foo.conf"
}
```

Helpers (`pkg_install`, `cask_install`, `link_file`, `ensure_line`, `run`, `have`, `$OS`, `$PM`) live in `lib/common.sh`.
Package names differ per package manager, so branch on `$PM` where needed (see `modules/kitty/module.sh`).

## Notes

- Claude Code or Karabiner may replace a symlinked settings file with a regular file when you change settings in their UI. If so, copy it back into the repo before re-running.
- CopyQ on Wayland/GNOME may not see clipboard changes; run it under XWayland (`QT_QPA_PLATFORM=xcb copyq`).
- To capture your CopyQ commands: CopyQ > File > Commands > Save, then put the file at `modules/copyq/copyq-commands.ini`.
