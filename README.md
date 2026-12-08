# dotfiles

This repository contains my system configuration managed by [chezmoi](https://chezmoi.io).

## Machines

`chezmoi init` asks on macOS whether it's **work** or **personal**. Linux is always **server** and never prompts.

## Install

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/REBELinBLUE/dotfiles/HEAD/install.sh)"
```

Installs Homebrew and chezmoi if needed, runs `brew bundle` and applies macOS defaults.

### Add custom commands

If `~/.config/extras.fish` exists, it will be sourced along with the other files. You can use this to add a few custom commands, or to add commands you don’t want to commit to a public repository.

## Final steps

Run the following commands to authenticate with various services

```bash
$ composer config --global github-oauth.github.com OAUTH_TOKEN  # FIXME: Get from 1password
$ ngrok authtoken OAUTH_TOKEN # FIXME: Get from 1password
$ asciinema auth
$ gh auth login # Should now use 1password
```