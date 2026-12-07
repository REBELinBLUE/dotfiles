# dotfiles

Dotfiles managed with [chezmoi](https://chezmoi.io).

## Machines

`chezmoi init` asks a Mac whether it's **work** or **personal**. Linux is always **server** and never prompts.

## Install

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/REBELinBLUE/dotfiles/HEAD/set.sh)"
```

Installs Homebrew and chezmoi if needed, asks work/personal, shows a diff
before replacing any existing file, runs `brew bundle` and optionally applies macOS defaults.