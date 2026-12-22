# Install Homebrew and everything in the Brewfile.

if [[ $OSTYPE == darwin* ]]; then
  brew=/opt/homebrew/bin/brew
else
  brew=/home/linuxbrew/.linuxbrew/bin/brew
fi

if [[ ! -x $brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

eval "$("$brew" shellenv bash)"
brew bundle --file=Brewfile
