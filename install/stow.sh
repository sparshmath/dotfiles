# Link each package folder into $HOME with GNU Stow.

packages=(btop gh ghostty git neomutt nvim zsh)
if is_mac; then
  packages+=(aerospace)
else
  packages+=(bash hypr mako rofi waybar)
fi

for brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x $brew ]] && eval "$("$brew" shellenv bash)"
done

if ! has stow; then
  echo "GNU Stow is missing. Run ./bootstrap.sh first." >&2
  exit 1
fi

# Existing configs are moved whole, so stow never mixes our files into them.
shopt -s dotglob nullglob
for package in "${packages[@]}"; do
  for path in "$package"/* "$package"/.config/*; do
    target=${path#"$package"/}
    [[ $target == .config ]] || backup "$HOME/$target"
  done
done
shopt -u dotglob nullglob

stow --restow --target="$HOME" "${packages[@]}"
