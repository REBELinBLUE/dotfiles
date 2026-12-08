#!/usr/bin/env bash

source $HOME/.local/share/chezmoi/old-stuff/scripts/utils/utils.sh

set -euo pipefail

# Remove stuff
packages_to_remove=(
    "pyenv"
)

for package in "${packages_to_remove[@]}"; do
    if brew list "$package" &>/dev/null; then
        e_arrow "Removing $package..."
        brew uninstall --zap "$package"
    fi
done

paths_to_remove=(
    "$HOME/.pyenv"
)

for path in "${paths_to_remove[@]}"; do
    if [ -e "$path" ] || [ -L "$path" ]; then
        e_arrow "Removing $path..."
        # -I asks once per path instead of once per file inside it
        rm -rI "$path"
    fi
done

e_success "Cleanup complete"
