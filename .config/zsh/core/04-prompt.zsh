# Prompt configuration
#
# Minimal prompt with git status, virtualenv indicator, and optional
# session tags.
#
# All dynamic segments are computed in a precmd hook and stored in
# variables, avoiding subshell forks on each prompt render.

# Disable the default virtualenv prompt modification. Python's venv
# activation script prepends "(venv)" to PS1, but we handle this
# ourselves for consistent styling.
#VIRTUAL_ENV_DISABLE_PROMPT=1

