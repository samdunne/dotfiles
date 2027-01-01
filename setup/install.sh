#!/usr/bin/env bash
# Set up a new Mac: Homebrew and its packages, macOS settings, then Touch ID for sudo.
# Afterwards, run ./sync.sh to install the dotfiles themselves.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

"$root/setup/scripts/brew.sh" "$root/configuration/init/Brewfile"
"$root/setup/scripts/macos.sh"
"$root/setup/scripts/touchid.sh"
