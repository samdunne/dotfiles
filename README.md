# Dotfiles

These are my dotfiles. There are many like them, but these are mine.

[![CI](https://github.com/samdunne/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/samdunne/dotfiles/actions/workflows/ci.yml)

## Set up a new Mac

```bash
git clone https://github.com/samdunne/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./setup/install.sh   # Homebrew, packages, macOS settings and Touch ID for sudo
./sync.sh            # the dotfiles themselves
```

Then turn on the SSH agent in 1Password, and create the local files below.

## Update

| Command | What it does |
|---|---|
| `./sync.sh --diff` | Shows what would change in your home directory |
| `./sync.sh` | Shows the same, then asks before copying |
| `./sync.sh --force` | Copies without asking |

Replaced files are saved in `~/.dotfiles-backups` first. Syncing only goes one way, so make changes here rather than in your home directory.

## Local files

This repository is public. These files hold everything private and are never synced:

| File | What goes in it |
|---|---|
| `~/.extra` | Settings for this Mac only, as `export NAME=value` |
| `~/.config/secrets/*.env` | Which 1Password secrets to load, and never the secrets themselves |
| `~/.gitconfig.local` | `user.email`, and any git settings for this Mac only |
| `~/.ssh/config.local` | Hosts on the home network |

## Secrets

Secrets stay in 1Password and are only given to the command that needs them. To set up a group called `aws`, create `~/.config/secrets/aws.env`:

```bash
AWS_ACCESS_KEY_ID="op://Private/AWS/access key id"
AWS_SECRET_ACCESS_KEY="op://Private/AWS/secret access key"
```

In 1Password, **Copy Secret Reference** in a field's menu gives you the `op://` address. Then run:

```bash
with_secrets aws terraform plan
```

This needs **Integrate with 1Password CLI** turned on in 1Password's developer settings.

## Terminal tools

| Use | To |
|---|---|
| `Ctrl-R` | Search your history |
| `Ctrl-T` | Find a file and add it to the command |
| `z proj` | Jump to a folder you've visited before |
| `zi` | Pick a folder from a list |
| `git diff` | See diffs in delta. Press `n` and `N` to move between files |
| `cat` | See files with syntax highlighting |

## Layout

| Path | Where it goes |
|---|---|
| `files/vimrc` | `~/.vimrc` |
| `configuration/ssh/config` | `~/.ssh/config` |
| `configuration/init/Brewfile` | Homebrew packages and apps |
| `setup/scripts/macos.sh` | macOS settings |
| `setup/scripts/touchid.sh` | Touch ID for `sudo` |

## Test

```bash
./test.sh
```

This lints the scripts, then syncs to a temporary home directory and starts bash there.
