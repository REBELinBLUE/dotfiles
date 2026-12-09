#!/usr/bin/env bash

source $HOME/.local/share/chezmoi/old-stuff/scripts/utils/utils.sh

set -euo pipefail

# Ask for the administrator password upfront
sudo -v

BREW_PREFIX="$(brew --prefix)"
SHELLS=("bash" "fish" "zsh")

for sh in "${SHELLS[@]}"; do
  SHELL_PATH="$BREW_PREFIX/bin/$sh"
  
  # Only add the shell if it is actually installed and not already in /etc/shells
  if [[ -x "$SHELL_PATH" ]] && ! grep -qxF "$SHELL_PATH" /etc/shells; then
    echo "$SHELL_PATH" | sudo tee -a /etc/shells > /dev/null
  fi
done

# Change default shell to Fish only if installed and not already the current shell
FISH_PATH="$BREW_PREFIX/bin/fish"
if [[ -x "$FISH_PATH" && "$SHELL" != "$FISH_PATH" ]]; then
  chsh -s "$FISH_PATH"
fi

# FIXME: This doesn't work if not running as an admin user
