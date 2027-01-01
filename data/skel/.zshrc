# Settings of zsh for KintsugiOS, close to /etc/zshrc on a Mac.

# name@computer folder %
PROMPT='%n@%m %1~ %# '

HISTFILE=${ZDOTDIR:-$HOME}/.zsh_history
HISTSIZE=2000
SAVEHIST=1000

# Accents that follow their letter stand on it.
setopt combining_chars

bindkey -e
# Option and an arrow go word by word; Control and an arrow as well.
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

# Names the package of a command that is not there, as in bash.
[[ ! -r /etc/zsh_command_not_found ]] || source /etc/zsh_command_not_found
