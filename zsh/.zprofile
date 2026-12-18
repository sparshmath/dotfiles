typeset -U path

for prefix in /opt/homebrew /home/linuxbrew/.linuxbrew; do
  [[ -x $prefix/bin/brew ]] && eval "$($prefix/bin/brew shellenv zsh)" && break
done
unset prefix

path=(~/.local/bin $path)

[[ -r ~/.orbstack/shell/init.zsh ]] && source ~/.orbstack/shell/init.zsh
