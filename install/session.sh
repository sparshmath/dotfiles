if ! is_mac; then
  link systemd/hyprland-session.target "$HOME/.config/systemd/user/hyprland-session.target"
fi
