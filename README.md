# dotfiles

This repository contains my system configuration managed by [chezmoi](https://chezmoi.io).

## Machines

`chezmoi init` asks a Mac whether it's **work** or **personal**. Linux is always **server** and never prompts.

## Install

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/REBELinBLUE/dotfiles/HEAD/set.sh)"
```

Installs Homebrew and chezmoi if needed, asks work/personal, shows a diff
before replacing any existing file, runs `brew bundle` and optionally applies macOS defaults.

### Add custom commands

If `~/.config/extras.fish` exists, it will be sourced along with the other files. You can use this to add a few custom commands, or to add commands you don’t want to commit to a public repository.


## Final steps

Run the following commands to authenticate with various services

```bash
$ composer config --global github-oauth.github.com OAUTH_TOKEN
$ gist --login
$ ngrok authtoken OAUTH_TOKEN
$ asciinema auth
$ gh auth login
```