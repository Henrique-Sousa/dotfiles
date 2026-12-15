source "$HOME/.config/shell/base.sh"

export PS1='\[\033[1;94m\]\u@\h:\w\[\033[00m\]$ '

export HISTCONTROL="ignoreboth:erasedups"
export HISTFILE="$XDG_STATE_HOME"/bash/history

shopt -s extglob;
# [ -f "$HOME/.config/configstore/.node_init.cjs" ] && case "$NODE_OPTIONS" in *"/.node_init.cjs"*) ;; *) export NODE_OPTIONS="${NODE_OPTIONS:+$NODE_OPTIONS }--require $HOME/.config/configstore/.node_init.cjs" ;; esac
