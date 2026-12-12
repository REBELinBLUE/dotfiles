#!/usr/bin/env bash
# Install the latest Node LTS via nvm when a newer one is released,
# carrying global npm packages over from the previous LTS.

set -uo pipefail

export NVM_DIR="$HOME/.nvm"
# shellcheck source=/dev/null
. /opt/homebrew/opt/nvm/nvm.sh --no-use || exit 1

latest=$(nvm version-remote --lts) || exit 1
current=$(nvm version 'lts/*')

if [ "$current" = "$latest" ]; then
    # noop
    #echo "Node LTS $latest is already installed"
elif [ "$current" = "N/A" ]; then
    nvm install --lts --latest-npm || exit 1
else
    nvm install --lts --latest-npm --reinstall-packages-from="$current" || exit 1
fi

# Stable path to the default version's bin for PATH (see fish 00-exports)
ln -sfn "$NVM_DIR/versions/node/$(nvm version default)" "$NVM_DIR/default"
