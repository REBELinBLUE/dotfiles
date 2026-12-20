#!/usr/bin/env bash
# Use the repo's own git hooks (.githooks/pre-commit lints the shell scripts)

set -euo pipefail

git -C "$CHEZMOI_WORKING_TREE" config core.hooksPath .githooks
