#!/usr/bin/env bash

source $HOME/.dotfiles/scripts/utils/utils.sh

if ! is_os "darwin"; then
    e_error "The setup script is only for OS X"
    exit 1
fi

if ! is_work_machine; then
    e_error "The dock script is only for the work machine"
    exit 1
fi

brew install dockutil

dockutil --remove all --no-restart
#dockutil --add /Applications/Safari.app --no-restart # Personal
dockutil --add /Applications/Google\ Chrome.app --no-restart # Work
#dockutil --add /Applications/Spark\ Desktop.app --no-restart # Personal
dockutil --add /Applications/Mimestream.app --no-restart # Work
#dockutil --add /Applications/Reminders.app --no-restart # Personal
dockutil --add /Applications/Things3.app --no-restart # Work
dockutil --add /Applications/Slack.app --no-restart # Work
dockutil --add /Applications/Visual\ Studio\ Code.app --no-restart
dockutil --add /Applications/PhpStorm.app --no-restart # Work
dockutil --add /Applications/IntelliJ\ IDEA.app --no-restart # Work
dockutil --add /Applications/DataGrip.app --no-restart # Work
dockutil --add /Applications/iTerm.app
#dockutil --add /Applications/MoneyWiz.app # Personal

brew uninstall dockutil
