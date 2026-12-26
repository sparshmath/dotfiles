if ! is_mac; then
  link syncthing/syncthing.service "$HOME/.config/systemd/user/syncthing.service"
fi
