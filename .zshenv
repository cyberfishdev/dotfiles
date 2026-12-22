# Set TERM env
: "${TERM:=xterm-256color}"
export TERM

# Set default editor
: "${EDITOR:=nvim}"
export EDITOR

# History config
export HISTFILE="${HOME}/.zsh_history"
export HISTSIZE=100_000
export SAVEHIST="${HISTSIZE}"

