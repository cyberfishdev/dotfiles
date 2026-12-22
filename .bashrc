# Set $EDITOR here as it does not work in home-manager
export EDITOR=nvim

# Generate FIDO2 SSH key
function ssh-genfido() {
     if [ "$#" -ne 1 ]; then
        echo "Usage: ssh-genfido <name>"
        return 1;
    else
        local name="$1"
        local privatekey="$HOME/.ssh/${name}_fido2"
        local publickey="${privatekey}.pub"
        ssh-keygen -t ed25519-sk -O "application=ssh:$name" -f "${privatekey}"
        chmod 600 "${privatekey}" "${publickey}"
        gum confirm "Copy public key to clipboard ?" && cat "${publickey}" | wl-copy
    fi
}

# Enter a Nix shell with specified packages
function shell() {
    if (( $# == 0 )); then
        echo "Usage: shell <package1> <package2> ..."
        return 1
    fi

    local args=()
    for pkg in "$@"; do
        args+=("nixpkgs#${pkg}")
    done

    nix shell "${args[@]}"
}


function size() {
    local file="$1"
    if [[ -z "$file" ]]; then
        echo "Usage: size <file|folder>"
        return 1
    fi
    du -h -d 0 "${file}"
}

function nixs() {
    local package="$1"
    if [[ -z "$package" ]]; then
        echo "Usage: search <package>"
        return 1
    fi
    nh search --limit 5 "${package}"
}

function nixpval() {
    local COL_GREEN=$'\e[32m'
    local COL_RED=$'\e[31m'
    local COL_RESET=$'\e[0m'

    local regex query tmp package width=0
    declare -A found

    #(($#)) || return 2

    if (($# == 0)); then
        printf 'nixpval - A small function to check if packages are valid nixpkgs\n'
        printf 'Usage: nixpval <package1> [package2 ...]\n'
        return 0
    fi


    for package in "$@"; do
        [[ ! "$package" =~ ^[a-zA-Z0-9+._-]+$ ]] && { printf 'Invalid package name: %s\n' "$package" >&2; return 2; }
        ((${#package} > width)) && width=${#package}
    done

    # Determine current system platform using impure evaluation
    local system
    system="$(nix eval --raw --impure --expr 'builtins.currentSystem')" || return 1

    # Build regex query for the detected platform
    regex="$(IFS='|'; printf '%s' "$*")"
    query="^legacyPackages\\.${system}\\.(${regex})$"
    tmp="$(mktemp)" || return 1

    if [[ -t 1 ]] && command -v gum >/dev/null 2>&1; then
        gum spin --spinner dot --title "Validating nixpkgs names..." -- \
            sh -c 'nix search nixpkgs "$1" --offline --json >"$2" 2>/dev/null' \
            _ "$query" "$tmp"
    else
        nix search nixpkgs "$query" --offline --json >"$tmp" 2>/dev/null
    fi

    (( $? == 0 )) || { rm -f "$tmp"; return 1; }

    # Extract package name and description using tab as delimiter
    while IFS=$'\t' read -r name desc; do
        found["$name"]="$desc"
    done < <(
        jq -r 'to_entries[] | "\(.key | split(".")[-1])\t\(.value.description)"' "$tmp"
    )

    rm -f "$tmp"

    for package in "$@"; do
        local color description
        if [[ ${found[$package]+_} ]]; then
            color="$COL_GREEN"
            description="${found[$package]}"
        else
            color="$COL_RED"
            description="-"
        fi

        # Disable colors for non-tty output
        [[ -t 1 ]] || color=
        printf '%s%-*s : %s%s\n' "$color" "$width" "$package" "$description" "$COL_RESET"
    done
}


function git-clone-subdir() {
  if [ "$#" -ne 2 ]; then
    echo "Usage: git-clone-subdir <repo-url> <subdir(s)>"
    echo "Example: git-clone-subdir github.com/user/repo 'dir1 dir2/subdir'"
    return 1
  fi

  repo_url=$1
  subdirs=$2

  # derive directory name from repo URL (strip .git if present)
  repo_dir=$(basename "${repo_url%/}")
  repo_dir=${repo_dir%.git}

  git clone --no-checkout --depth=1 --filter=tree:0 "$repo_url" || return 2
  cd "$repo_dir" || return 3

  # initialize sparse-checkout (git v2.25+ supports sparse-checkout)
  git sparse-checkout init --no-cone || return 4
  git sparse-checkout set $subdirs || return 5
  git checkout || return 6

  cd ..
}


function open() {
    local program=$@
    nohup "${program}" &>/dev/null &
    return 0
}

# Autocompletion for the open() function
_open_autocomplete() {
    local executables
    executables=$(compgen -c) # Get all commands in $PATH
    COMPREPLY=($(compgen -W "${executables}" -- "${COMP_WORDS[1]}"))
}

complete -F _open_autocomplete open

# Nixos rebuild rebuild switch helper
function nrs() {
    local flakepath="/etc/nixos"
    nh os switch "${flakepath}" --hostname "${HOSTNAME}" --no-rom
}

# Commands that should be applied only for interactive shells.
[[ $- == *i* ]] || return

HISTCONTROL=ignorespace
HISTFILESIZE=100000
HISTIGNORE=reboot:poweroff:pwd:whoami:ls
HISTSIZE=10000

shopt -s histappend
shopt -s checkwinsize
shopt -s extglob
shopt -s globstar
shopt -s checkjobs

alias cat=bat
alias ll='ls -lah'
alias la='ls -a'
alias gis='git status'
alias cd2='cd ../../ && echo "Going up 2 directories" && pwd'
alias cd3='cd ../../../ && echo "Going up 3 directories" && pwd'
alias cd4='cd ../../../../ && echo "Going up 4 directories" && pwd'
alias cd5='cd ../../../../../ && echo "Going up 5 directories" && pwd'
alias vim=nvim
alias copy=wl-copy
alias grep=rg
alias lg=lazygit
alias paste=wl-paste
alias lf=yazi
alias ide=neovide
alias jq=jaq

# Load only in interactive mode
if [[ :$SHELLOPTS: =~ :(vi|emacs): ]]; then

    source "$(bash-preexec-path)"

    # Init fzf
    if command -v fzf >/dev/null 2>&1; then
            export FZF_DEFAULT_OPTS=" \
                --color=bg+:#363A4F,bg:#1e2030,spinner:#F4DBD6,hl:#ED8796 \
                --color=fg:#CAD3F5,header:#ED8796,info:#C6A0F6,pointer:#F4DBD6 \
                --color=marker:#B7BDF8,fg+:#CAD3F5,prompt:#C6A0F6,hl+:#ED8796 \
                --color=selected-bg:#494D64 \
                --color=border:#6E738D,label:#CAD3F5 "
    fi


    # Init startship
    if command -v starship >/dev/null 2>&1; then
        if [[ $TERM != "dumb" ]]; then
            eval "$(starship init bash)"
            export STARSHIP_CONFIG=~/.config/starship/starship.toml
        fi
    fi

    # Init Carapace
    if command -v carapace >/dev/null 2>&1; then
        source <(carapace _carapace bash)
    fi
    
    # Init atuin
    if command -v atuin >/dev/null 2>&1; then
        eval "$(atuin init bash --disable-up-arrow)"
    fi

    # Init direnv
    if command -v direnv >/dev/null 2>&1; then
        eval "$(direnv hook bash)"
    fi

    # Init zoxide
    if command -v zoxide >/dev/null 2>&1; then
        eval "$(zoxide init bash)"
        alias cd=z
    fi



fi

# uv
export PATH="/home/johannes/.local/bin:$PATH"

