link scripts/j "$HOME/.local/bin/j"
link scripts/pubweb "$HOME/.local/bin/pubweb"
if ! is_mac; then
  link scripts/codium "$HOME/.local/bin/codium"
fi
