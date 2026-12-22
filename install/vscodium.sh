# Link VSCodium's settings, including for the Flatpak version.

if is_mac; then
  link vscodium/settings.json "$HOME/Library/Application Support/VSCodium/User/settings.json"
else
  link vscodium/settings.json "$HOME/.config/VSCodium/User/settings.json"
fi

flatpak_data="$HOME/.var/app/com.vscodium.codium"
if [[ -d $flatpak_data ]]; then
  link vscodium/settings.json "$flatpak_data/config/VSCodium/User/settings.json"
fi
