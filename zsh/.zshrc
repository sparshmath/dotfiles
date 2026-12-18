[[ -o login ]] || source ~/.zprofile

eval "$(starship init zsh)"

[[ -n $HERDR_SESSION ]] && ~/.local/bin/herdr

if [[ $OSTYPE == darwin* ]]; then
  secret() { security find-generic-password -a "$USER" -s "$1" -w 2>/dev/null; }
else
  secret() { secret-tool lookup service "$1" 2>/dev/null; }
fi

alias l="ls -lah"
alias ..="cd .."
alias s0="sudo shutdown -h now"
alias zshrc="nvim ~/.zshrc"
alias todo="nvim ~/Documents/todo.txt"
alias write='[[ -f ~/tmp.txt ]] && rm ~/tmp.txt || nvim ~/tmp.txt'

alias gcm="git checkout master && git pull"
alias gmod="git diff master --name-only"
alias gmodev="git diff dev --name-only"
alias gandu="git reset --soft HEAD~1"

alias dev="cd ~/dev"
alias pdev="cd ~/pdev"
alias notes="cd ~/Documents/Notes"
alias books="cd ~/Books"
alias vid="cd ~/Videos"

[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
