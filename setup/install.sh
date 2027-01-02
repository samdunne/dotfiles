#!/usr/bin/env bash
# Set up a new Mac: Homebrew and its packages, macOS settings, then Touch ID for sudo.
# Afterwards, run ./sync.sh to install the dotfiles themselves.
#
#   ./setup/install.sh             what every Mac needs, including a work laptop
#   ./setup/install.sh --personal  also install Brewfile.personal
set -euo pipefail

usage() {
  sed -n '2,6s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
}

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
brewfiles=("$root/configuration/init/Brewfile")

case "${1:-}" in
  '') ;;
  -p | --personal) brewfiles+=("$root/configuration/init/Brewfile.personal") ;;
  -h | --help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

"$root/setup/scripts/brew.sh" "${brewfiles[@]}"
"$root/setup/scripts/macos.sh"
"$root/setup/scripts/touchid.sh"
