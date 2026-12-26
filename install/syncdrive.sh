if ! is_mac; then
  link syncdrive/syncdrive "$HOME/.local/bin/syncdrive"
  link syncdrive/syncdrive.service "$HOME/.config/systemd/user/syncdrive.service"
  link syncdrive/syncdrive.timer "$HOME/.config/systemd/user/syncdrive.timer"
fi
