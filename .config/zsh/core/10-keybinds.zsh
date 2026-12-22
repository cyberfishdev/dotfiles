# ctrl + e to edit command line
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^e' edit-command-line

# ctrl + d to exit shells
__exit_zsh() { exit }
zle -N __exit_zsh
bindkey '^D' __exit_zsh

# Enable hjkl completion menu-selection key bindings
zmodload zsh/complist
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
