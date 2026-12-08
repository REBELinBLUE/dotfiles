#!/usr/bin/env bash

source $HOME/.local/share/chezmoi/scripts/utils/utils.sh

set -euo pipefail

# Remove stuff
packages_to_remove=(

)

for package in "${packages_to_remove[@]}"; do
    if brew list "$package" &>/dev/null; then
        e_arrow "Removing $package..."
        brew uninstall --zap "$package"
    fi
done

e_success "Cleanup complete"
