[[ $- == *i* ]] || return

# Omarchy's session startup needs bash as the login shell, so hand over to zsh here instead of chsh.
if command -v zsh >/dev/null && [[ -z $BASH_EXECUTION_STRING && $SHLVL == 1 && $(ps -o comm= -p $PPID) != *zsh ]]; then
  shopt -q login_shell && exec zsh --login
  exec zsh
fi
