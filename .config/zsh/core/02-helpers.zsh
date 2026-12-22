# Shared helper functions for zsh configuration
#
# Common utilities used throughout the zsh config. Loaded early (05-)
# so all other config files can use these helpers.

# Command existence check
# Usage: has git && git status
# Usage: has git fzf jq && echo "all installed"
has() {
  local cmd
  for cmd in "$@"; do
    (( $+commands[$cmd] )) || return 1
  done
}
