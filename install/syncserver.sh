if ! is_mac; then
  link syncserver/syncserver "$HOME/.local/bin/syncserver"
  link syncserver/syncserver.service "$HOME/.config/systemd/user/syncserver.service"
  link syncserver/syncserver.timer "$HOME/.config/systemd/user/syncserver.timer"
fi
