repo=$(pwd -P)
backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

has() { command -v "$1" >/dev/null; }
is_mac() { [[ $OSTYPE == darwin* ]]; }

# True if a path is a link into this repo, or a folder containing one.
is_ours() {
  local path
  while IFS= read -r -d '' path; do
    [[ $(realpath "$path" 2>/dev/null) == "$repo"/* ]] && return 0
  done < <(find "$1" -type l -print0 2>/dev/null)
  [[ $(realpath "$1" 2>/dev/null) == "$repo"/* ]]
}

# Move an existing config out of the way, unless it's already ours.
backup() {
  [[ -e $1 || -L $1 ]] || return 0
  is_ours "$1" && return 0

  local dest="$backup_dir/${1#"$HOME"/}"
  mkdir -p "$(dirname "$dest")"
  mv "$1" "$dest"
  echo "Backed up $1 -> $dest"
}

# link <file in repo> <destination>
link() {
  backup "$2"
  mkdir -p "$(dirname "$2")"
  ln -sfn "$repo/$1" "$2"
}
