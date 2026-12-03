if [ -f ~/.bashrc ]; then . ~/.bashrc; fi

eval $(keychain --eval --quiet --absolute --dir "$XDG_RUNTIME_DIR"/keychain)
