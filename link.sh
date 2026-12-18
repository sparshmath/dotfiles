#!/usr/bin/env bash
set -euo pipefail
shopt -s dotglob nullglob
cd "$(dirname "$0")"
repo=$(pwd -P)

common=(btop gh ghostty git nvim tmux zsh)

case "$(uname -s)" in
  Darwin)
    packages=("${common[@]}" aerospace hammerspoon marta)
    vscodium="$HOME/Library/Application Support/VSCodium/User"
    firefox=/Applications/Firefox.app/Contents/MacOS/firefox
    firefox_profiles="$HOME/Library/Application Support/Firefox/Profiles"
    ;;
  Linux)
    packages=("${common[@]}" bash)
    vscodium="$HOME/.config/VSCodium/User"
    firefox=firefox
    firefox_profiles="$HOME/.mozilla/firefox"
    ;;
  *)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# A target is ours if it resolves into the repo, or is a real directory stow already linked files into.
ours() {
  [[ $(realpath -q "$1") == "$repo"/* ]] && return 0
  local link
  while IFS= read -r -d '' link; do
    [[ $(realpath -q "$link") == "$repo"/* ]] && return 0
  done < <(find "$1" -mindepth 1 -type l -print0 2>/dev/null)
  return 1
}

# Move foreign configs aside whole, so stow never merges our files into someone else's directory.
backup() {
  [[ -e $1 || -L $1 ]] || return 0
  ours "$1" && return 0
  local dest="$backup_dir/${1#"$HOME"/}"
  mkdir -p "$(dirname "$dest")"
  mv "$1" "$dest"
  echo "Backed up $1 -> $dest"
}

link() {
  backup "$2"
  mkdir -p "$(dirname "$2")"
  ln -sfn "$repo/$1" "$2"
}

for pkg in "${packages[@]}"; do
  for path in "$pkg"/* "$pkg"/.config/* "$pkg/Library/Application Support"/*; do
    rel=${path#"$pkg"/}
    [[ $rel == .config || $rel == Library ]] && continue
    backup "$HOME/$rel"
  done
done

stow --restow --target="$HOME" "${packages[@]}"

link vscodium/settings.json "$vscodium/settings.json"

if command -v "$firefox" >/dev/null; then
  for profile in default personal work; do
    [[ -d $firefox_profiles/$profile ]] || "$firefox" -CreateProfile "$profile $firefox_profiles/$profile"
    link firefox/user.js "$firefox_profiles/$profile/user.js"
  done
fi
