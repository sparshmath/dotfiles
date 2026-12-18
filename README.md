# dotfiles

macOS and Linux (Omarchy). Packages come from Homebrew on both; configs are [GNU Stow](https://www.gnu.org/software/stow/) packages linked into `$HOME`.

```sh
git clone https://github.com/sparshmath/dotfiles ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

`bootstrap.sh` installs Homebrew and the `Brewfile`, then runs `link.sh`. Re-run `link.sh` alone after adding or changing packages. Existing configs that would be replaced are moved to `~/.dotfiles-backup/<timestamp>/`.

| Packages | Where |
|---|---|
| `btop` `gh` `ghostty` `git` `nvim` `tmux` `zsh` | everywhere |
| `aerospace` `hammerspoon` `marta` | macOS |
| `bash` | Linux (starts zsh from bash; Omarchy breaks if the login shell is changed with `chsh`) |
| `vscodium/settings.json`, `firefox/user.js` | linked by `link.sh` to each OS's app directory |

Untracked, per machine:

- `~/.zshrc.local`: work aliases, machine paths, API keys via `$(secret NAME)` from the OS keyring
- `~/.gitconfig.local`: overrides the default (personal) git identity; `~/pdev/` and `~/.dotfiles/` always use the personal one
