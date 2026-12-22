# dotfiles

Configs for macOS and Linux, using [Homebrew](https://brew.sh) and [GNU Stow](https://www.gnu.org/software/stow/).

```sh
git clone https://github.com/sparshmath/dotfiles ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

On Fedora this also installs a Hyprland desktop; set `NO_HYPR=1` to skip it.

Run `link.sh` after adding a config. Files it replaces are moved to `~/.dotfiles-backup/`.

Untracked, per machine: `~/.zshrc.local`, `~/.gitconfig.local` and `~/.config/syncdrive.conf`.
