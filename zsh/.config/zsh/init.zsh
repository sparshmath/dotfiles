# Prompt
(( $+commands[starship] )) && eval "$(starship init zsh)"

# Suggestions from history as you type
suggestions=$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r $suggestions ]] && source $suggestions
unset suggestions

# Attach to herdr when started inside one of its sessions
[[ -n $HERDR_SESSION ]] && (( $+commands[herdr] )) && herdr
