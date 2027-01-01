#!/usr/bin/env bash
# Copy the dotfiles in this repository into the home directory.
#
#   ./sync.sh          show what would change, then ask
#   ./sync.sh --diff   only show what would change
#   ./sync.sh --force  don't ask
#
# Anything replaced is first copied to ~/.dotfiles-backups/<timestamp>.
set -euo pipefail

usage() {
  sed -n '2,8s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
}

mode=ask
case "${1:-}" in
  '') ;;
  -d | --diff) mode="diff" ;;
  -f | --force) mode=force ;;
  -h | --help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup="$HOME/.dotfiles-backups/$(date +%Y%m%d-%H%M%S)"

# files/vimrc goes to ~/.vimrc, and configuration/ssh/config to ~/.ssh/config
sources=()
targets=()
for dir in files configuration; do
  while IFS= read -r -d '' path; do
    source="$dir/${path#./}"
    target="$HOME/.${path#./}"
    if ! cmp -s "$root/$source" "$target"; then
      sources+=("$source")
      targets+=("$target")
    fi
  done < <(cd "$root/$dir" && find . -type f ! -name .DS_Store -print0 | sort -z)
done

if [ "${#sources[@]}" -eq 0 ]; then
  echo "Everything is already in sync."
  exit 0
fi

for i in "${!sources[@]}"; do
  if [ -e "${targets[$i]}" ]; then
    diff -u -L "current: ${targets[$i]}" -L "new: ${sources[$i]}" "${targets[$i]}" "$root/${sources[$i]}" || true
  else
    echo "new file: ${targets[$i]}"
  fi
done

[ "$mode" = diff ] && exit 0

if [ "$mode" = ask ]; then
  echo
  read -rp "Update ${#sources[@]} files in $HOME? (y/n) " reply
  [[ "$reply" =~ ^[Yy]$ ]] || exit 1
fi

# New folders and backups are private, because ssh and gpg insist on it.
umask 077
backed_up=0
for i in "${!sources[@]}"; do
  target="${targets[$i]}"
  if [ -e "$target" ]; then
    saved="$backup/${target#"$HOME"/}"
    mkdir -p "$(dirname "$saved")"
    cp -p "$target" "$saved"
    backed_up=1
  fi
  mkdir -p "$(dirname "$target")"
  cp "$root/${sources[$i]}" "$target"
done

echo "Updated ${#sources[@]} files."
[ "$backed_up" -eq 0 ] || echo "The previous versions are in $backup"
echo "Open a new terminal to use them."
