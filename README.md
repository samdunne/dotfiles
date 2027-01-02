# Dotfiles

These are my dotfiles. There are many like them, but these are mine.

[![CI](https://github.com/samdunne/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/samdunne/dotfiles/actions/workflows/ci.yml)

## Set up a new Mac

```bash
git clone https://github.com/samdunne/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./setup/install.sh --personal   # Homebrew, packages, macOS settings and Touch ID for sudo
./sync.sh                       # the dotfiles themselves
```

Then turn on the SSH agent in 1Password, and create the local files below. On a work laptop, follow these steps instead.

## Set up a work laptop

Check first that IT allows Homebrew and 1Password, and that you have admin rights.

1. Clone the repository as above, then run `./setup/install.sh` without `--personal`. That leaves out the private apps, and the network tools that security software may flag.
2. Run `./sync.sh --diff` and look for git or SSH settings from IT that would be replaced. Move any you need into the local files below, then run `./sync.sh`.
3. Make a signing key for the work address. Keep your personal key off the laptop, and the work address off your personal key:

   ```bash
   gpg --quick-generate-key "Your Name <you@work.example>" ed25519 sign 2y
   ```

4. Put the address and the key's fingerprint in `~/.gitconfig.local`. Until you do, commits fail because they ask for the personal key:

   ```ini
   [user]
   	email = you@work.example
   	signingkey = <fingerprint>
   ```

5. Add the output of `gpg --armor --export you@work.example` to your GitHub account, and verify the address there.
6. Turn on the SSH agent in 1Password, and save the laptop's GitHub public key as `~/.ssh/public/github.pub`. Without 1Password, set another `IdentityAgent` under `Host *` in `~/.ssh/config.local`.

### Work repositories on a personal Mac

Put the work `[user]` block in `~/.gitconfig.work`, and add this to the end of `~/.gitconfig.local`:

```ini
[includeIf "hasconfig:remote.*.url:https://github.com/work-org/**"]
	path = ~/.gitconfig.work
[includeIf "hasconfig:remote.*.url:git@github.com:work-org/**"]
	path = ~/.gitconfig.work
```

The two entries cover HTTPS and SSH remotes, and the organisation's name is case-sensitive. They apply once a repository has a matching remote, so check `git config user.email` before the first commit in a new one.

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
| `~/.gitconfig.local` | `user.email`, `user.signingkey` if it isn't the personal key, and any git settings for this Mac only |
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
| `configuration/init/Brewfile` | Homebrew packages and apps for every Mac |
| `configuration/init/Brewfile.personal` | Extras for a personal Mac |
| `setup/scripts/macos.sh` | macOS settings |
| `setup/scripts/touchid.sh` | Touch ID for `sudo` |

## Test

```bash
./test.sh
```

This lints the scripts, then syncs to a temporary home directory and starts bash there.
