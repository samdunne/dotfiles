#!/usr/bin/env bash
# Let Touch ID approve sudo. Your password still works, and macOS updates leave
# this file alone. To undo it: sudo rm /etc/pam.d/sudo_local
set -euo pipefail

target="${1:-/etc/pam.d/sudo_local}"
active='^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so'

if grep -qsE "$active" "$target"; then
  echo "Touch ID for sudo is already on."
  exit 0
fi

# Don't touch rules that something else put here
if [ -e "$target" ]; then
  echo "$target already exists. Add this line to it yourself:" >&2
  echo "auth       sufficient     pam_tid.so" >&2
  exit 1
fi

# Only use sudo where it's needed, so this can be tested on an ordinary file
run=()
[ -w "$(dirname "$target")" ] || run=(sudo)

new="$(mktemp)"
trap 'rm -f "$new"' EXIT
echo "auth       sufficient     pam_tid.so" > "$new"
${run[@]+"${run[@]}"} install -m 444 "$new" "$target"

echo "Touch ID for sudo is on. Try it in a new terminal with: sudo -k; sudo true"
