# dotfiles

This repository contains my system configuration managed by [chezmoi](https://chezmoi.io).

## Machines

`chezmoi init` asks on macOS whether it's **work** or **personal**. Linux is always **server** and never prompts. Windows is not supported.

## Machines

`chezmoi init` asks a Mac once whether it's **work** or **personal**; Linux is
always **server** and never prompts. The answer lives in
`~/.config/chezmoi/chezmoi.toml` (re-ask with `chezmoi init --prompt`).

## Layout

Everything chezmoi manages is under `home/`, files follow a certain [naming convention](https://www.chezmoi.io/reference/target-types/) but as the scripts have additional functionality they are as follow

- `.chezmoiscripts/run_after_*`: Sets up symlinks on macOS when the source files become available
- `.chezmoiscripts/run_onchange_after_brew-bundle.sh.tmpl`: Runs whenever `dot_brewfile.tmpl` changes to run `brew bundle` to install new software. Updates are done by topgrade. Does not remove things which have been removed from the file (see below)
- `.chezmoiscripts/run_onchange_after_composer-install.sh.tmpl`: Runs whenever `dot_composer/composer.lock` changes to install new composer packages
- `.chezmoiscripts/run_onchange_after_fisher.sh.tmpl`: Runs whenever `private_dot_config/fish/fish_plugins.tmpl` changes to install new fisher plugins.
- `.chezmoiscripts/run_onchange_after_gpg.sh.tmpl`: Runs whenever any GPG config changes to restart gpgconf
- `.chezmoiscripts/run_onchange_after_helm-plugins.sh.tmpl`: Runs whenever `dot_helmplugins` changes to install new helm plugins.
- `.chezmoiscripts/run_onchange_after_httpie-plugins.sh.tmpl`: Runs whenever `dot_httpieplugins` changes to install new helm plugins.
- `.chezmoiscripts/run_onchange_after_krewfile.sh.tmpl`: Runs whenever `dot_krewfile` changes to run install krew plugins
- `.chezmoiscripts/run_onchange_after_nvm-lts.sh.tmpl`: Setup nvm to install the latest lts release initally

These scripts only set up the inital applications, plugins etc or install new ones when the relevant file changes. Updates are done by Topgrade. They never remove things, see the next second

### Cleaning up

When removing things from dotfiles

- `.chezmoiremove.tmpl`: If a file is to be removed, add the paths to cause them to be removed from all machines.
- `run_onchange_after_cleanup.sh.tmpl`: Add to the arrays to cause brew packages, helm plugins, krew plugins, fisher plugins & httpie plugins to be removed.

## Install

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/REBELinBLUE/dotfiles/HEAD/install.sh)"
```

This install chezmoi and applies the repo.

On macOS it will also install homebrew and run `brew bundle`, then optionally apply macOS defaults.

### Add custom commands

If `~/.config/extras.fish` exists, it will be sourced along with the other files. You can use this to add a few custom commands, or to add commands you don’t want to commit to a public repository.

## TODO

* Test on a new Mac
* Figure out how to make it work without 1password setup, and then finish when 1password is available
* Migrate linode and RPI dotfiles