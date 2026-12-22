[[ -o login ]] || source ~/.zprofile

source ~/.config/zsh/functions.zsh
source ~/.config/zsh/aliases.zsh
source ~/.config/zsh/init.zsh

# Machine-specific config (untracked)
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
