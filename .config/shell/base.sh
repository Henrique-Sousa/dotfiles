# export TERM='xterm-256color'
export EDITOR='/usr/bin/vim'

# XDG base directory
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

export INPUTRC="$XDG_CONFIG_HOME/readline/inputrc"
export XINITRC="$XDG_CONFIG_HOME/x11/xinitrc"
export XSERVERRC="$XDG_CONFIG_HOME/x11/xserverrc"
export XAUTHORITY="$XDG_RUNTIME_DIR/Xauthority"
export SCREENDIR="${XDG_RUNTIME_DIR}/screen"
export SCREENRC="$XDG_CONFIG_HOME/screen/screenrc"
export W3M_DIR="$XDG_STATE_HOME/w3m"
export PYTHON_HISTORY="$XDG_STATE_HOME/python_history"
export PYTHONPYCACHEPREFIX="$XDG_CACHE_HOME/python"
export PYTHONUSERBASE="$XDG_DATA_HOME/python"
export _JAVA_OPTIONS=-Djava.util.prefs.userRoot="$XDG_CONFIG_HOME/java"
export GRADLE_USER_HOME="$XDG_DATA_HOME/gradle"
export NODE_REPL_HISTORY="$XDG_STATE_HOME/node_repl_history"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export BUN_INSTALL="$XDG_DATA_HOME/bun"
export BUN_INSTALL_CACHE_DIR="$XDG_CACHE_HOME/bun"
export NVM_DIR="$XDG_DATA_HOME/nvm"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export PUB_CACHE="$XDG_CACHE_HOME/dart/pub"
export SQLITE_HISTORY="$XDG_STATE_HOME/sqlite_history"
export PSQLRC="$XDG_CONFIG_HOME/pg/psqlrc"
export PSQL_HISTORY="$XDG_STATE_HOME/psql_history"
export PGPASSFILE="$XDG_CONFIG_HOME/pg/pgpass"
export PGSERVICEFILE="$XDG_CONFIG_HOME/pg/pg_service.conf"
export DOOMDIR="$XDG_CONFIG_HOME/doom"
export SDKMAN_DIR="$XDG_DATA_HOME/sdkman"

add_to_path() {
    case ":$PATH:" in
        *":$1:"*) ;; # Already in PATH, do nothing
        *) export PATH="$1:$PATH" ;; # Not in PATH, prepend it
    esac
}
add_to_path "$BUN_INSTALL/bin"

# source /usr/share/nvm/nvm.sh
# source /usr/share/nvm/bash_completion

#export LESS='-R --use-color -Dd+r$Du+b'
LESS='-R'
export LESS_TERMCAP_mb=$'\e[1;31m'     # begin bold
export LESS_TERMCAP_md=$'\e[1;33m'     # begin blink
export LESS_TERMCAP_so=$'\e[01;44;37m' # begin reverse video
export LESS_TERMCAP_us=$'\e[01;37m'    # begin underline
export LESS_TERMCAP_me=$'\e[0m'        # reset bold/blink
export LESS_TERMCAP_se=$'\e[0m'        # reset reverse video
export LESS_TERMCAP_ue=$'\e[0m'        # reset underline

# smart case as default for less
LESS+=' -i'

export LESS

export LC_COLLATE="C"

# set LS_COLORS from the default dircolors database; TERM is overridden just for
# dircolors because its TERM filter list does not include e.g. alacritty/kitty/foot
if command -v dircolors >/dev/null; then
    eval "$(TERM=xterm-256color dircolors -b)"
fi

alias ls='ls --color=auto --group-directories-first'
alias grep='grep --color=auto'

# ! vi --version &> /dev/null && alias vi='vim'
! command -v view &> /dev/null && alias view='vim -R'


alias nview='nvim -R'

alias nvsy='NVIM_APPNAME=nvim-sylvan nvim'

alias lunarvim='nvim -u ~/code/LunarVim/init.lua'
alias lazyvim='XDG_CONFIG_HOME=~/code/LazyVim/ XDG_DATA_HOME=/tmp/lazyvim-data XDG_CACHE_HOME=/tmp/lazyvim-cache nvim'
alias nvchad='XDG_CONFIG_HOME=~/code/NvChad XDG_DATA_HOME=/tmp/nvchad-data XDG_CACHE_HOME=/tmp/nvchad-cache nvim'

add_to_path "$HOME/code/doomemacs/bin"
alias doom="doom emacs -nw"

add_to_path "$HOME/.local/bin"

wlog() {
    LOG_FILE="$HOME/notas/to-do/work/sitana/log/$(date +%F).csv"
    echo "$(date +%H:%M), " >> "$LOG_FILE"
    vim "$LOG_FILE"
}

# disable terminal freezing with ctrl + s in interactive sessions
# allowing to do a forward-search-history with ctrl + s
[[ $- == *i* ]] && stty -ixon

_load_sdkman() {
    unset -f sdk java gradle mvn kotlin _load_sdkman 2>/dev/null
    [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"
}
for cmd in sdk java gradle mvn kotlin; do
    eval "$cmd() { _load_sdkman; $cmd \"\$@\"; }"
done


export MOSH_ESCAPE_KEY=$'\x11'
