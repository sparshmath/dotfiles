# dotfiles

Configs for macOS and Linux, using [Homebrew](https://brew.sh) and [GNU Stow](https://www.gnu.org/software/stow/).

```sh
git clone https://github.com/sparshmath/dotfiles ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

On Fedora this also installs a Hyprland desktop; set `NO_HYPR=1` to skip it.

Run `link.sh` after adding a config. Files it replaces are moved to `~/.dotfiles-backup/`.

## Machine-specific files

Untracked:

- `~/.zshrc.local`, `~/.gitconfig.local`
- `~/.config/neomutt.local`: mail account
- `~/.config/syncdrive.conf`: backup drive
- `~/.config/syncserver.conf`: server
- `~/.newsboat/james-clear.url`: private feed link

`grub/` holds the boot menu and disk password themes. Install them with `sudo grub/install.sh` and `sudo grub/install-password.sh`.
