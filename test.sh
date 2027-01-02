#!/usr/bin/env bash
# Lint every shell file, then check the dotfiles work in a throwaway home directory.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v shellcheck >/dev/null 2>&1; then
  echo "shellcheck is required. Install it with: brew install shellcheck" >&2
  exit 127
fi

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

scripts=()
while IFS= read -r -d '' file; do
  IFS= read -r first_line < "$file" || true
  if [[ "$first_line" =~ ^#!.*sh$ ]]; then
    scripts+=("$file")
  fi
done < <(find . -type f -not -path './.git/*' -print0)
shellcheck "${scripts[@]}"
echo "ok: linted ${#scripts[@]} shell files"

home="$(mktemp -d)"
trap 'rm -rf "$home"' EXIT

echo "original" > "$home/.vimrc"
HOME="$home" ./sync.sh --diff >/dev/null
[ "$(cat "$home/.vimrc")" = original ] || fail "--diff changed a file"
echo n | HOME="$home" ./sync.sh >/dev/null && fail "answering no should stop"
[ "$(cat "$home/.vimrc")" = original ] || fail "answering no changed a file"
echo "ok: sync.sh changes nothing without a yes"

HOME="$home" ./sync.sh --force >/dev/null
cmp -s files/vimrc "$home/.vimrc" || fail "sync did not install .vimrc"
cmp -s configuration/ssh/config "$home/.ssh/config" || fail "sync did not install .ssh/config"
grep -qx original "$home"/.dotfiles-backups/*/.vimrc || fail "sync did not back up .vimrc"
[ "$(HOME="$home" ./sync.sh --diff)" = "Everything is already in sync." ] || fail "second sync should be a no-op"
echo "ok: sync.sh installs, backs up and is repeatable"

# Homebrew's bash is the login shell. Fall back to the system one.
bash_bin="$(command -v bash)"
for args in -lic -ic -lc; do
  # shellcheck disable=SC2016
  output="$(env -i HOME="$home" USER="$(id -un)" TERM=xterm-256color PATH=/usr/bin:/bin:/usr/sbin:/sbin \
    "$bash_bin" "$args" 'echo "editor=$EDITOR"' 2>&1 </dev/null |
    grep -vE 'cannot set terminal process group|no job control in this shell' || true)"
  [ "$output" = "editor=vim" ] || fail "bash $args printed: $output"
done
echo "ok: bash starts cleanly"

touch "$home/.bash_history"
chmod 644 "$home/.bash_history"
env -i HOME="$home" TERM=xterm-256color PATH=/usr/bin:/bin:/usr/sbin:/sbin \
  "$bash_bin" -ic true >/dev/null 2>&1 </dev/null
[ "$(stat -f %Lp "$home/.bash_history")" = 600 ] || fail "other accounts can read the shell history"
echo "ok: shell history is private"

# A stand-in for 1Password's op, which prints what it was asked to run
mkdir -p "$home/stub" "$home/.config/secrets"
printf '#!/bin/sh\nprintf "[%%s]" "$@"\n' > "$home/stub/op"
chmod +x "$home/stub/op"
touch "$home/.config/secrets/demo.env"
# shellcheck disable=SC2016
output="$(HOME="$home" PATH="$home/stub:$PATH" "$bash_bin" -c \
  'source "$HOME/.functions"; with_secrets demo printf "a b" c')"
[ "$output" = "[run][--env-file=$home/.config/secrets/demo.env][--][printf][a b][c]" ] ||
  fail "with_secrets ran: $output"
# shellcheck disable=SC2016
if HOME="$home" PATH="$home/stub:$PATH" "$bash_bin" -c \
  'source "$HOME/.functions"; with_secrets missing true' >/dev/null 2>&1; then
  fail "with_secrets should stop if the name doesn't exist"
fi
echo "ok: with_secrets passes commands to 1Password unchanged"

pam="$home/sudo_local"
./setup/scripts/touchid.sh "$pam" >/dev/null
[ "$(cat "$pam")" = "auth       sufficient     pam_tid.so" ] || fail "touchid.sh wrote the wrong rule"
./setup/scripts/touchid.sh "$pam" >/dev/null || fail "touchid.sh should be repeatable"
echo "auth required something_else.so" > "$home/custom"
./setup/scripts/touchid.sh "$home/custom" >/dev/null 2>&1 && fail "touchid.sh replaced someone else's rules"
grep -qx "auth required something_else.so" "$home/custom" || fail "touchid.sh changed someone else's rules"
echo "ok: touchid.sh is repeatable and leaves other rules alone"

HOME="$home" git config --global --list >/dev/null || fail "gitconfig does not parse"
ssh -F "$home/.ssh/config" -G github.com >/dev/null 2>&1 || fail "ssh config does not parse"
echo "ok: git and ssh accept their configs"
