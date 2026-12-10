# dotfiles

This repository contains my dotfiles (and some other things) managed by [chezmoi](https://chezmoi.io).

## Install

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/REBELinBLUE/dotfiles/HEAD/install.sh)"
```

This installs chezmoi and applies the repo.

During install, `chezmoi init` asks on macOS whether it's the **work** or **personal** machine. Linux is always **server** and never prompts. Windows is not supported.

On macOS it will also install homebrew and run `brew bundle`, then optionally apply macOS defaults.

## Layout

Everything chezmoi manages is under `home/`, files follow a certain [naming convention](https://www.chezmoi.io/reference/target-types/) but as the scripts have additional functionality they are as follow

- `.chezmoiscripts/run_after_01-hide-opt.sh.tmpl`: Hides `/opt` in Finder. Only runs when `/opt` exists and isn't already hidden
- `.chezmoiscripts/run_after_02-docker-login.sh.tmpl`: Logs in to Docker Hub using credentials from 1Password
- `.chezmoiscripts/run_after_03-vscode-cli-symlink.sh.tmpl`: Symlinks `/usr/local/bin/code` to the VS Code CLI. Only runs when VS Code is installed and the link is missing or wrong
- `.chezmoiscripts/run_after_04-dropshare-ffmpeg.sh.tmpl`: Symlinks `/usr/local/bin/ffmpeg-static` to Homebrew's `ffmpeg`, which Dropshare uses to convert screen recordings. Only runs when Dropshare is installed and the link is missing or wrong

- `.chezmoiscripts/run_onchange_after_01-brew-insall.sh.tmpl`: Runs whenever `dot_brewfile.tmpl` changes to run `brew bundle` to install new software. Updates are done by topgrade. Does not remove things which have been removed from the file (see below)
- `.chezmoiscripts/run_onchange_after_02-fisher-update.sh.tmpl`: Runs whenever `private_dot_config/fish/fish_plugins.tmpl` changes to run `fisher update`, which syncs plugins with the file: installs new ones, updates all of them and removes any no longer listed. Installs fisher itself on a new machine
- `.chezmoiscripts/run_onchange_after_03-composer-install.sh.tmpl`: Runs whenever `dot_composer/composer.lock` changes to install new composer packages
- `.chezmoiscripts/run_onchange_after_04-helm-plugins-install.sh.tmpl`: Runs whenever `dot_helmplugins` changes to install new helm plugins
- `.chezmoiscripts/run_onchange_after_05-httpie-plugins-install.sh.tmpl`: Runs whenever `dot_httpieplugins` changes to install new HTTPie plugins
- `.chezmoiscripts/run_onchange_after_06-krewfile-instll.sh.tmpl`: Runs whenever `dot_krewfile` changes to run `krewfile`, which syncs krew plugins and indexes with the file: installs new ones and removes any no longer listed
- `.chezmoiscripts/run_onchange_after_07-nvm-lts-install.sh.tmpl`: Runs once to install the latest Node LTS with nvm, make it the default and symlink it to `~/.nvm/default` for the fish `PATH`. Only runs again if the script itself changes
- `.chezmoiscripts/run_onchange_after_99-gpgconf-restart.sh.tmpl`: Runs whenever `gpg.conf`, `dirmngr.conf`, `gpg-agent.conf` or `scdaemon.conf` changes to stop the GPG daemons with `gpgconf --kill all`, so they pick up the new config when next started. Does nothing unless MacGPG2 is installed


These scripts set up the initial applications, plugins etc, or install new ones when the relevant file changes. Updates are done by Topgrade. Apart from fisher and krewfile, which sync with their files, they never remove things, see the next section

### Cleaning up

When removing things from dotfiles

- `.chezmoiremove.tmpl`: If a file is to be removed, add the paths to cause them to be removed from all machines.
- `.chezmoiscripts/run_onchange_before_01-cleanup.sh.tmpl`: Add to the arrays to cause brew packages, helm plugins & httpie plugins to be removed, or paths to be deleted (asks for confirmation). Fisher and krew plugins don't need adding here, just remove them from `fish_plugins.tmpl` or `dot_krewfile`

### Adding custom variables & functions to fish

If `~/.config/extras.fish` exists, it will be sourced along with the other files. You can use this to add a few custom functions, or to add variables you don’t want to commit to a public repository.

## TODO

* Test on a new Mac
* Figure out how to make it work without 1password setup, and then finish when 1password is available
* Migrate linode and RPI dotfiles