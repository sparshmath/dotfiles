#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

case "$(uname -s)" in
  Darwin)
    xcode-select -p >/dev/null 2>&1 || { xcode-select --install; echo "Re-run after the Command Line Tools finish installing."; exit 1; }
    brew=/opt/homebrew/bin/brew
    ;;
  Linux)
    if command -v pacman >/dev/null; then
      sudo pacman -S --needed --noconfirm base-devel procps-ng curl file git zsh
    elif command -v apt-get >/dev/null; then
      sudo apt-get update && sudo apt-get install -y build-essential procps curl file git zsh
    fi
    brew=/home/linuxbrew/.linuxbrew/bin/brew
    ;;
  *)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

[[ -x $brew ]] || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$("$brew" shellenv bash)"
brew bundle --file=Brewfile

./link.sh

cat <<'EOF'

Done. Machine-specific config goes in ~/.zshrc.local and ~/.gitconfig.local (untracked).
Secrets live in the OS keyring; export them from ~/.zshrc.local with "$(secret NAME)":
  macOS: security add-generic-password -U -a "$USER" -s NAME -w
  Linux: secret-tool store --label=NAME service NAME
Firefox: in about:profiles make 'default' the default profile; in personal and work allow
  google.com and github.com under Settings > Privacy & Security > History > Manage Exceptions.
EOF
