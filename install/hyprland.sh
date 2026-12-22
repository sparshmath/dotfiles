# Install the Hyprland desktop (Fedora only). Skip it with NO_HYPR=1.

hyprland_packages=(
  brightnessctl cliphist ghostty grim hypridle hyprland hyprlock hyprpicker
  hyprpolkitagent jq libnotify mako pavucontrol playerctl rofi slurp swaybg
  waybar wl-clipboard xdg-desktop-portal-hyprland xdg-terminal-exec xdg-user-dirs
)

# add_copr <owner> <project>
add_copr() {
  local release file="/etc/yum.repos.d/$1-$2.repo"
  release=$(. /etc/os-release && echo "$VERSION_ID")
  [[ -e $file ]] && return 0
  curl -fsSL "https://copr.fedorainfracloud.org/coprs/$1/$2/repo/fedora-$release/$1-$2-fedora-$release.repo" |
    as_root tee "$file" >/dev/null
}

if [[ -z ${NO_HYPR:-} && -e /etc/fedora-release ]]; then
  add_copr sdegler hyprland
  add_copr scottames ghostty
  if [[ -e /run/ostree-booted ]]; then
    as_root rpm-ostree install --idempotent --allow-inactive "${hyprland_packages[@]}"
  else
    as_root dnf install -y "${hyprland_packages[@]}"
  fi
fi
