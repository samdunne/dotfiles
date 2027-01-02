#!/usr/bin/env bash
# Install Homebrew, everything in the given Brewfiles, and make its bash the login shell.
set -euo pipefail

: "${1:?usage: brew.sh <Brewfile>...}"

if [ ! -x /opt/homebrew/bin/brew ] && [ ! -x /usr/local/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  eval "$(/usr/local/bin/brew shellenv)"
fi

# bash-completion is for bash 3.2 and conflicts with the version for bash 4+.
if brew list --formula --versions bash-completion >/dev/null; then
  brew uninstall bash-completion
fi

brew update
for brewfile in "$@"; do
  brew bundle --file="$brewfile"
done

brew_bash="$(brew --prefix)/bin/bash"
if ! grep -qxF "$brew_bash" /etc/shells; then
  echo "$brew_bash" | sudo tee -a /etc/shells >/dev/null
fi
if [ "$(dscl . -read "$HOME" UserShell | awk '{ print $2 }')" != "$brew_bash" ]; then
  chsh -s "$brew_bash"
fi
