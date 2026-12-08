#!/usr/bin/env bash

set -euo pipefail

kubectl krew uninstall images
kubectl krew uninstall tree
kubectl krew uninstall neat
kubectl krew uninstall ctx
kubectl krew uninstall ns

# Remove stuff
packages_to_remove=(

)

for package in "${packages_to_remove[@]}"; do
    if brew list "$package" &>/dev/null; then
        #e_arrow "Removing $package..."
        brew uninstall --zap "$package"
    fi
done

#e_success "Cleanup complete"
