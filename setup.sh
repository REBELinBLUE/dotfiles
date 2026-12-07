#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

info() { printf "\033[0;34m[info]\033[0m %s\n" "$1"; }
success()   { printf "\033[0;32m✔ [ok]\033[0m   %s\n" "$1"; }

if [ "$(uname)" = Darwin ]; then
    if ! command -v brew &>/dev/null; then
        info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    success "homebrew installed - $(brew --version | head -1 | awk '{print $2}')"    

    command -v chezmoi &>/dev/null || brew install chezmoi
else
    command -v chezmoi &>/dev/null || sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
    export PATH="$HOME/.local/bin:$PATH"
fi

success "chezmoi installed - $(chezmoi --version | awk '{print $3}')"

# FIXME: Add this when moved to ~/.dotfiles
#chezmoi init --source "$DOTFILES_DIR"

chezmoi apply

success "dotfiles applied"

if [ "$(uname)" = Darwin ]; then
    echo ""
    read -p "Apply macOS defaults? (y/N) " apply_defaults
    if [[ "$apply_defaults" =~ ^[Yy] ]]; then
        bash "$DOTFILES_DIR/macos/defaults.sh"
        success "macOS defaults applied"
    fi
fi

echo ""
success "All done!"