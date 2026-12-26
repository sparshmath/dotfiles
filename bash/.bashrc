# Distro defaults
for file in /etc/bashrc /etc/bash.bashrc; do
  [[ -r $file ]] && source "$file"
done
unset file

# Paths
brew=/home/linuxbrew/.linuxbrew/bin/brew
[[ -x $brew ]] && eval "$($brew shellenv bash)"
unset brew
[[ :$PATH: == *":$HOME/.local/bin:"* ]] || export PATH="$HOME/.local/bin:$PATH"

command -v nvim >/dev/null && export EDITOR=nvim VISUAL=nvim

# Interactive shells only
[[ $- == *i* ]] || return 0

# Switch to zsh, unless NO_ZSH is set
parent=$(cat "/proc/$PPID/comm" 2>/dev/null)
if [[ -z $NO_ZSH && -z $BASH_EXECUTION_STRING && $parent != zsh ]] && command -v zsh >/dev/null; then
  shopt -q login_shell && exec zsh --login
  exec zsh
fi
unset parent

alias l='ls -lah'
alias ..='cd ..'
alias dev='cd ~/dev'
alias news='newsboat'

# Prompt
command -v starship >/dev/null && eval "$(starship init bash)"
