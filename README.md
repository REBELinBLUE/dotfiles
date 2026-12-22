# dotfiles

This repository contains my dotfiles (and some other things) managed by [chezmoi](https://chezmoi.io).

## Install

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/REBELinBLUE/dotfiles/HEAD/install.sh)"
```

This installs chezmoi and applies the repo.

During install, `chezmoi init` asks on macOS whether it's the **work** or **personal** machine, and for an admin username to use for `sudo` tasks (leave blank if your own user is an admin). Linux is always **server** and never prompts. Windows is not supported.

1Password-backed files (Composer auth, Dropshare keys, Docker login etc.) are only created if the `op` CLI was installed when `chezmoi init` ran. On a fresh Mac, sign in to 1Password after the first apply and run `chezmoi init` again.

On macOS it will also install homebrew and run `brew bundle`, then optionally apply macOS defaults.

## Layout

Everything chezmoi manages is under `home/`, files follow a certain [naming convention](https://www.chezmoi.io/reference/target-types/) but as the scripts have additional functionality they are as follows

- `.chezmoiscripts/run_after_01-hide-opt.sh.tmpl`: Hides `/opt` in Finder. Only runs when `/opt` exists and isn't already hidden
- `.chezmoiscripts/run_after_02-docker-login.sh.tmpl`: Logs in to Docker Hub using credentials from 1Password. Only runs when the macOS keychain has no Docker Hub credential
- `.chezmoiscripts/run_after_03-dropshare-ffmpeg.sh.tmpl`: Symlinks `/usr/local/bin/ffmpeg-static` to Homebrew's `ffmpeg`, which Dropshare uses to convert screen recordings. Only runs when Dropshare is installed and the link is missing or wrong
- `.chezmoiscripts/run_after_04-docker-services.sh.tmpl`: Runs `docker compose up -d --remove-orphans` on each stack in `private_dot_config/docker-services/<stack>/compose.yaml.tmpl` (`~/.config/docker-services/<stack>/compose.yaml`, compose project `<stack>`): `dockhand` (on `127.0.0.1:3000`, with `~/.config/docker-services` and `/Volumes/Workspace` mounted read-write at their host paths so it can adopt stacks) and, only on a work machine with `op` installed, `dropshare` (`dropshare-sftp`, an SSH/SFTP server on `127.0.0.1:2222` serving `~/Dropshare`, authenticated with the Dropshare key, and `dropshare-http`, which serves the uploads read-only on `127.0.0.1:48213`). The wanted stacks are listed in the script and must match `.chezmoiignore`; a known stack that is not wanted on the machine (including `docker-services`, the single stack before the split) is taken down with `docker compose down`. Only runs when colima is installed and a compose file has changed since it was last applied (the hash is kept in `~/.local/state/docker-services/`), a service's container is missing, or an unwanted stack still has containers; waits up to a minute for colima to start. Removing a service from a file removes its container. Topgrade's `Docker services` step (`exact_topgrade.d/docker-services.toml.tmpl`) pulls newer images for every stack and recreates the containers that use them

- `.chezmoiscripts/run_onchange_after_01-brew-install.sh.tmpl`: Runs whenever `private_dot_homebrew/Brewfile.tmpl` (`~/.homebrew/Brewfile`, which `brew bundle --global` finds) or one of the Brewfiles in `.chezmoitemplates/` (`all`, `personal`, `work`) changes to run `brew bundle` to install new software. Updates are done by topgrade. Does not remove things which have been removed from the file (see below)
- `.chezmoiscripts/run_onchange_after_02-fisher-update.sh.tmpl`: Runs whenever `private_dot_config/fish/fish_plugins.tmpl` changes to run `fisher update`, which syncs plugins with the file: installs new ones, updates all of them and removes any no longer listed. Installs fisher itself on a new machine
- `.chezmoiscripts/run_onchange_after_03-composer-install.sh.tmpl`: Runs whenever `dot_composer/composer.lock` changes to install new composer packages
- `.chezmoiscripts/run_onchange_after_04-helm-plugins-install.sh.tmpl`: Runs whenever `packages.helm` in `.chezmoidata/packages.yaml` changes to install new helm plugins
- `.chezmoiscripts/run_onchange_after_05-httpie-plugins-install.sh.tmpl`: Runs whenever `packages.httpie` in `.chezmoidata/packages.yaml` changes to install new HTTPie plugins
- `.chezmoiscripts/run_onchange_after_06-nvm-lts-install.sh.tmpl`: Runs once to install the latest Node LTS with nvm, make it the default and symlink it to `~/.nvm/default` for the fish `PATH`. Only runs again if the script itself changes
- `.chezmoiscripts/run_onchange_after_07-bat-cache.sh.tmpl`: Runs whenever `private_dot_config/bat/themes/Afterglow.tmTheme` changes to rebuild bat's cache with `bat cache --build`, which bat needs before it can use a custom theme. macOS only
- `.chezmoiscripts/run_onchange_after_08-npm-install.sh.tmpl`: Runs whenever `packages.npm` in `.chezmoidata/packages.yaml` changes to install new global npm packages into the default nvm Node. `nvm-lts-update` carries them over when a new LTS is installed
- `.chezmoiscripts/run_onchange_after_09-pie-extensions-install.sh.tmpl`: Runs whenever `packages.pie` in `.chezmoidata/packages.yaml` changes to install new PHP extensions with PIE into every Homebrew PHP version (`php`, `php@8.4`, ...). Topgrade upgrades them with `~/.local/bin/pie-upgrade`. Failures (often an extension not supporting a new PHP version yet) are only warnings, so change the list to retry
- `.chezmoiscripts/run_onchange_after_load-launchagents.sh.tmpl`: Runs whenever the 1Password `SSH_AUTH_SOCK` LaunchAgent changes to reload it. The agent links the 1Password SSH agent socket to launchd's `SSH_AUTH_SOCK`, so GUI apps and terminals use it
- `.chezmoiscripts/run_onchange_after_99-gpgconf-restart.sh.tmpl`: Runs whenever `gpg.conf`, `dirmngr.conf`, `gpg-agent.conf` or `scdaemon.conf` changes to stop the GPG daemons with `gpgconf --kill all`, so they pick up the new config when next started. Does nothing unless Homebrew `gnupg` is installed
- `.chezmoiscripts/run_once_after_10-git-hooks.sh`: Runs once to point this repo's `core.hooksPath` at `.githooks/`, which turns on the pre-commit lint (see Linting)

The helm, HTTPie, npm and PIE scripts build their lists from `.chezmoidata/packages.yaml` when rendered, so no list file is written to `~`, and editing a list changes the script, which makes chezmoi rerun it.

These scripts set up the initial applications, plugins etc, or install new ones when the relevant file changes. Updates are done by Topgrade. Apart from fisher, which syncs with its file, they never remove things, see the next section

### Cleaning up

When removing things from dotfiles

- `.chezmoiremove.tmpl`: If a file is to be removed, add the paths to cause them to be removed from all machines.
- `.chezmoiscripts/run_onchange_before_01-cleanup.sh.tmpl`: Add to the lists in `.chezmoidata/remove.yaml` to cause brew packages, helm plugins, krew plugins, httpie plugins, PHP extensions & global npm packages to be removed, or paths to be deleted (asks for confirmation). Reruns whenever those lists change. It also lists any installed Homebrew packages missing from the Brewfiles (`brew bundle cleanup`, report only), so it reruns whenever the Brewfile changes. Fisher plugins don't need adding here, just remove them from `fish_plugins.tmpl`.

### Other files

- `.chezmoiexternal.toml`: Clones nano syntax highlighting into `~/.local/share/nano-highlight`, refreshed weekly
- `private_dot_config/bat/themes/Afterglow.tmTheme`: bat theme with the same rules as the Afterglow theme VS Code uses, so files look the same in both. Only the background and gutter differ: they're the Afterglow terminal theme's
- `macos/defaults.sh`: macOS defaults, optionally applied by `install.sh`
- `macos/apps.sh`: Settings for apps that aren't part of macOS (iTerm2, Cyberduck, Transmission, Hazel's Trash settings, Shottr, Moom, Dropshare, LaunchOS, Caffeine, Yojam, SnippetsLab and Unclutter), optionally applied by `install.sh`. Each app is skipped if it isn't installed, and quit first if it's running so it doesn't write over them. Sandboxed apps (Shottr, Caffeine, SnippetsLab, Unclutter) are skipped with a message until they've been opened once, as macOS only creates the container they read settings from on first launch. Most Dropshare settings, including connections, are encrypted and have to be set up in the app
- `macos/shells.sh`: Adds Homebrew's bash, fish and zsh to `/etc/shells` and makes fish the default shell (run manually, needs an admin user)
- `macos/dock.sh`: Resets the Dock to the work or personal set of apps, using chezmoi's `machine` value or a `work`/`personal` argument (run manually)
- `docs/yubikey-gpg.md`: Steps for creating a GPG key and moving its subkeys onto a YubiKey
- `docs/hazel.md`: How to connect Hazel to its rules, which sync through iCloud Drive rather than chezmoi
- `docs/vorssaint.md`: Which installed apps Vorssaint could replace, and which it can't
- `docs/starship-options.py`: Lists the Starship modules and options `starship.toml` doesn't use, by comparing it with the schema for a Starship release. Run it after an upgrade: it ends with what changed since the baseline in `docs/starship-options.json`, which `--update` rewrites
- `old/`: Legacy files, no longer used by anything but kept around as they are interesting...

### Linting

`scripts/lint.sh` checks every shell script in the repo with `bash -n` and `shellcheck --severity=warning`, and every fish file for syntax errors. Templates are first rendered with `chezmoi execute-template`, once for each machine profile (`work` and `personal` on macOS, `server` on Linux, or name them: `scripts/lint.sh server`). It also fails a script whose shebang isn't on the first line once rendered. Fish files (`*.fish`, `*.fish.tmpl` or a fish shebang) are checked with `fish --no-execute`, rendered per profile when they're templates; they're skipped with a warning if fish isn't installed. 1Password reads return placeholders from `scripts/op-stub`, so nothing asks you to sign in. `old/` is skipped.

It runs from `.githooks/pre-commit` before each commit (skip it with `git commit --no-verify`), and from `.github/workflows/lint.yml` for pushes to `main` and for pull requests, with one job per profile: `work` and `personal` on macOS, `server` on Linux.

## TODO

* Test on a new Mac
* Migrate linode and RPI dotfiles