# Sourced from ~/.zshrc by machine-setup. Everything is guarded, so it is safe on machines
# where a tool is missing. No secrets here: those go in ~/.config/machine-setup/local.zsh.

alias vi='nvim'
alias vim='nvim'
alias tf='terraform'

[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && export PATH="$PYENV_ROOT/bin:$PATH"
(( $+commands[pyenv] )) && eval "$(pyenv init -)"

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"

(( $+commands[mise] )) && eval "$(mise activate zsh)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"
(( $+commands[fzf] )) && eval "$(fzf --zsh)"

# completion
autoload -Uz compinit && compinit
autoload -U +X bashcompinit && bashcompinit
(( $+commands[terraform] )) && complete -o nospace -C "$commands[terraform]" terraform
(( $+commands[terragrunt] )) && complete -o nospace -C "$commands[terragrunt]" terragrunt

# machine-local, untracked
[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/machine-setup/local.zsh" ] \
  && . "${XDG_CONFIG_HOME:-$HOME/.config}/machine-setup/local.zsh"
