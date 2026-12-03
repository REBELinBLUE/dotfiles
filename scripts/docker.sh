#!/usr/bin/env bash

set -euo pipefail

mkdir -p "$HOME/.docker/"

config="$HOME/.docker/config.json"

if [[ ! -s "$config" ]]; then
  printf '{}' > "$config"
fi

plugin_dir="$(brew --prefix)/lib/docker/cli-plugins"
tmp="$(mktemp "${config}.XXXXXX")"
#trap 'rm -f "$tmp"' EXIT

jq --arg plugin_dir "$plugin_dir" \
  '.credsStore = "osxkeychain" | .cliPluginsExtraDirs = [$plugin_dir]' \
  "$config" > "$tmp"

mv -f "$tmp" "$config"
