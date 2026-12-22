# enable extended glob qualifiers (N, [1], ~, etc.)
setopt extended_glob

# General zsh options
#
# Shell options, history settings, and key bindings for a comfortable
# interactive experience. Includes Ctrl+E to edit command line and
# smart history search with arrow keys.

unsetopt BEEP               # do no beep on errors
unsetopt LIST_BEEP          # do not beep on anbiguous completion
unsetopt COMPLETE_ALIASES   # do not prevent aliases from being substituted before completion is attempted

setopt AUTO_CD              # auto cd into typed directory
setopt CHASE_LINKS          # resolve symlinks to their true values when changing directory
setopt GLOB_DOTS            # do not require a leading '.' in a filename to be matched explicitly
setopt INTERACTIVE_COMMENTS # allow comments in interactive shell
setopt LIST_PACKED          # make the completion list occupying less lines

# history configs
setopt APPEND_HISTORY       # keep history of commands
setopt EXTENDED_HISTORY     # add timestamp and duration to the history
setopt SHARE_HISTORY        # share history across all sessions in real-time
setopt HIST_REDUCE_BLANKS   # get rid of superfluous blank lines
setopt HIST_VERIFY          # perform history expansion and reload the line into the editing buffer
setopt HISTIGNORESPACE      # do not save in history commands that starts by a space

# Explicitly unset to keep duplicate entries, allowing to audit commands ran on
# this machine in the right order
unsetopt HIST_IGNORE_ALL_DUPS

