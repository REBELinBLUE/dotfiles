#!/usr/bin/env bash

set -euo pipefail

# Remove stuff
packages_to_remove=(
    "switchaudio-osx"
    "aws-vault"
    "aws-nuke"
    "vault"
    "liquibase"
    "claude-code@beta"
)

for package in "${packages_to_remove[@]}"; do
    if brew list "$package" &>/dev/null; then
        #e_arrow "Removing $package..."
        brew uninstall --zap "$package"
    fi
done

#e_success "Cleanup complete"
