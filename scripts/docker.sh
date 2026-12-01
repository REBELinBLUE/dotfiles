#!/usr/bin/env bash

mkdir -p ~/.docker/cli-plugins

ln -sfn $(brew --prefix)/opt/docker-compose/bin/docker-compose ~/.docker/cli-plugins/docker-compose
ln -sfn $(brew --prefix)/opt/docker-buildx/bin/docker-buildx ~/.docker/cli-plugins/docker-buildx
#ln -sfn $(brew --prefix)/opt/docker-credential-helper/bin/docker-credential-osxkeychain ~/.docker/cli-plugins/docker-credential-osxkeychain
#ln -sfn $(brew --prefix)/opt/docker-clean/bin/docker-clean ~/.docker/cli-plugins/docker-clean

# FIXME: Populate credstore in docker config

# FIXME: Implement
#https://github.com/abiosoft/colima/issues/1431
# https://github.com/abiosoft/colima/issues/1431#issuecomment-4583502829
# FIXME: Move

# FIXME: Remove this once XDG_CONFIG_HOME is gone
ln -s ~/.config/colima ~/.colima
