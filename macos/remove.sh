#!/usr/bin/env bash

set -euo pipefail

# Remove stuff
packages_to_remove=(

)

for package in "${packages_to_remove[@]}"; do
    if brew list "$package" &>/dev/null; then
        #e_arrow "Removing $package..."
        brew uninstall --zap "$package"
    fi
done

brew untap localstack/tap
rm /usr/local/bin/m

#e_success "Cleanup complete"
