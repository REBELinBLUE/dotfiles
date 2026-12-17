#!/usr/bin/env bash

# Resets the Dock to a fixed set of apps for a work or personal machine.
# The machine type comes from chezmoi's data, or can be passed as the first argument.

set -euo pipefail

export PATH="/opt/homebrew/bin:$PATH"

machine="${1:-$(chezmoi execute-template '{{ .machine }}')}"

if [[ "$machine" != "work" && "$machine" != "personal" ]]; then
  echo "Usage: $0 [work|personal] (got '$machine')" >&2
  exit 1
fi

brew install dockutil

dockutil --remove all --no-restart

if [[ "$machine" == "work" ]]; then
  dockutil --add /Applications/Google\ Chrome.app --no-restart
  dockutil --add ~/Applications/Mimestream.app --no-restart
  dockutil --add /Applications/Things3.app --no-restart
  dockutil --add /Applications/Slack.app --no-restart
else
  dockutil --add /Applications/Safari.app --no-restart
  dockutil --add /Applications/Spark\ Desktop.app --no-restart
  dockutil --add /Applications/Reminders.app --no-restart
fi

dockutil --add ~/Applications/iTerm.app --no-restart
dockutil --add ~/Applications/Visual\ Studio\ Code.app --no-restart

if [[ "$machine" == "work" ]]; then
  dockutil --add ~/Applications/PhpStorm.app --no-restart
  dockutil --add ~/Applications/IntelliJ\ IDEA.app --no-restart
  dockutil --add ~/Applications/DataGrip.app --no-restart
  dockutil --add ~/Applications/k8sman.app --no-restart
else
  dockutil --add /Applications/MoneyWiz.app --no-restart
fi

killall Dock

brew uninstall dockutil
