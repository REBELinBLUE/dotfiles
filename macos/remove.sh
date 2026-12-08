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

cargo uninstall jless
cargo uninstall cargo-update
cargo uninstall cargo-cache
cargo uninstall git-tools

rm -rf ~/.cargo

#e_success "Cleanup complete"
