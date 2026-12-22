# Link the desktop's fonts (Linux only).

if ! is_mac; then
  for font in fonts/*; do
    link "$font" "$HOME/.local/share/$font"
  done
  if has fc-cache; then fc-cache -f; fi
fi
