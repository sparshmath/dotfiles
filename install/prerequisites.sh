# Install what Homebrew itself needs.

as_root() {
  if [[ $EUID == 0 ]]; then "$@"; else sudo "$@"; fi
}

if [[ $OSTYPE == darwin* ]]; then
  if ! xcode-select -p >/dev/null 2>&1; then
    xcode-select --install
    echo "Re-run after the Command Line Tools finish installing."
    exit 1
  fi
elif [[ -e /run/ostree-booted ]]; then
  : # Image-based distros like Silverblue already include everything.
elif command -v apt-get >/dev/null; then
  as_root apt-get update
  as_root apt-get install -y build-essential procps curl file git
elif command -v dnf >/dev/null; then
  as_root dnf install -y gcc gcc-c++ make procps-ng curl file git
elif command -v pacman >/dev/null; then
  as_root pacman -S --needed --noconfirm base-devel procps-ng curl file git
elif command -v zypper >/dev/null; then
  as_root zypper --non-interactive install gcc gcc-c++ make procps curl file findutils git
fi

for cmd in curl file git ps; do
  if ! command -v "$cmd" >/dev/null; then
    echo "Install '$cmd' with your package manager, then re-run." >&2
    exit 1
  fi
done
