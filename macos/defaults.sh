#!/usr/bin/env bash

# From https://macos-defaults.com

set -euo pipefail

# Close any open System Settings panes, to prevent them from overriding
# settings we're about to change
osascript -e 'tell application "System Settings" to quit'

# Ask for the administrator password upfront
sudo -v

# Keep-alive: update existing `sudo` time stamp until `osx.sh` has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

###############################################################################
# General UI/UX                                                               #
###############################################################################

# Set sidebar icon size to small
defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 1

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Automatically quit printer app once the print jobs complete
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Restart automatically if the computer freezes
#sudo systemsetup -setrestartfreeze on

# Check for software updates daily, not just once per week
defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

# Disable Resume system-wide
defaults write NSGlobalDomain NSQuitAlwaysKeepsWindows -bool false

# Disable smart quotes as they’re annoying when typing code
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false

# Disable smart dashes as they’re annoying when typing code
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Dark mode, and dark app icons
defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"
defaults write NSGlobalDomain AppleIconAppearanceTheme -string "RegularDark"

# Prefer tabs when opening documents: Never
defaults write NSGlobalDomain AppleWindowTabbingMode -string "manual"

# Turn off window tiling by dragging to screen edges, and margins between tiled windows
defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

# Hide Siri from menu bar
defaults write com.apple.Siri StatusMenuVisible -bool false

# Hide the input source (keyboard layout) menu from the menu bar
defaults write com.apple.TextInputMenu visible -bool false

# Menu bar: show battery percentage
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true

###############################################################################
# Trackpad, mouse, keyboard, Bluetooth accessories, and input                 #
###############################################################################

# Trackpad tracking speed
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 0.875

# Keyboard navigation: Tab moves focus between all controls
defaults write NSGlobalDomain AppleKeyboardUIMode -int 2

# Trackpad: tap to click, for this user and the login screen
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Trackpad: two-finger click for right-click (corner click off)
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 0
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool true
defaults -currentHost write NSGlobalDomain com.apple.trackpad.enableSecondaryClick -bool true

# Trackpad: three-finger swipe between full-screen apps
defaults -currentHost write NSGlobalDomain com.apple.trackpad.threeFingerHorizSwipeGesture -int 2
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerHorizSwipeGesture -int 2

# Trackpad: disable three-finger tap to look up
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerTapGesture -int 0
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerTapGesture -int 0

# Trackpad: enable the App Exposé gesture
defaults write com.apple.dock showAppExposeGestureEnabled -bool true

# Don't turn dictation on automatically
defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0

# Set language and text formats
defaults write NSGlobalDomain AppleLanguages -array "en-GB"
defaults write NSGlobalDomain AppleLocale -string "en_GB"

# Set the timezone; see `sudo systemsetup -listtimezones` for other values
sudo systemsetup -settimezone "Europe/London" > /dev/null

###############################################################################
# Screen                                                                      #
###############################################################################

# Require password immediately after sleep or screen saver begins
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

# Save screenshots in PNG format (other options: BMP, GIF, JPG, PDF, TIFF)
defaults write com.apple.screencapture type -string "png"

# Show mouse clicks in screen recordings
defaults write com.apple.screencapture showsClicks -bool true

###############################################################################
# Photos                                                                      #
###############################################################################

# Prevent Photos from opening automatically when devices are plugged in
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

###############################################################################
# Safari                                                                      #
###############################################################################

# Web Inspector in WebKit views
defaults write -g WebKitDeveloperExtras -bool true

###############################################################################
# Finder                                                                      #
###############################################################################

# Finder: keep folders on top, in windows and on the desktop
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder _FXSortFoldersFirstOnDesktop -bool true

# Set Home as the default location for new Finder windows
# For other paths, use `PfLo` and `file:///full/path/here/`
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder NewWindowTargetPath -string "file://$HOME/"

# Show icons for hard drives, servers, and removable media on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Finder: show status bar
defaults write com.apple.finder ShowStatusBar -bool true

# Finder: show path bar
defaults write com.apple.finder ShowPathbar -bool true

# When performing a search, search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Enable spring loading for directories
defaults write NSGlobalDomain com.apple.springing.enabled -bool true

# Remove the spring loading delay for directories
defaults write NSGlobalDomain com.apple.springing.delay -float 0.5

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:arrangeBy grid" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:gridSpacing 85" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:iconSize 96" ~/Library/Preferences/com.apple.finder.plist

# Use column view in all Finder windows by default
# Four-letter codes for the view modes: `icnv` icon, `Nlsv` list, `clmv` column, `glyv` gallery
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"

# Disable the warning when changing a file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Expand all File Info panes
defaults write com.apple.finder FXInfoPanesExpanded -dict \
    Comments -bool true \
    MetaData -bool true \
    Name -bool true \
    General -bool true \
    OpenWith -bool true \
    Privileges -bool true

###############################################################################
# Dock and hot corners                                                        #
###############################################################################

# Set the icon size of Dock items to 70 pixels
defaults write com.apple.dock tilesize -int 70

# Show indicator lights for open applications in the Dock
defaults write com.apple.dock show-process-indicators -bool true

# Minimize windows into their application’s icon
defaults write com.apple.dock minimize-to-application -bool true

# Keep the Dock visible (don't automatically hide it)
defaults write com.apple.dock autohide -bool false

# Make Dock icons of hidden applications translucent
defaults write com.apple.dock showhidden -bool true

# Don’t show recent applications in Dock
defaults write com.apple.dock show-recents -bool false

# Hot corner: bottom right starts the screen saver
defaults write com.apple.dock wvous-br-corner -int 5
defaults write com.apple.dock wvous-br-modifier -int 0

###############################################################################
# Window Manager                                                              #
###############################################################################

# Disable "Click wallpaper to reveal Desktop"
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false

# Displays have separate Spaces
defaults write com.apple.spaces spans-displays -bool true

###############################################################################
# TextEdit                                                                    #
###############################################################################

# Use plain text mode for new TextEdit documents
defaults write com.apple.TextEdit RichText -int 0

# Open and save files as UTF-8 in TextEdit
defaults write com.apple.TextEdit PlainTextEncoding -int 4
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

###############################################################################
# iTerm 2                                                                     #
###############################################################################

# open -g -a /Applications/iTerm.app $HOME/.dotfiles/prefs/IR_Black.itermcolors
# open -g -a /Applications/iTerm.app $HOME/.dotfiles/prefs/Afterglow.itermcolors

# Specify the preferences directory. The ~ is literal: iTerm2 expands it itself
# shellcheck disable=SC2088
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "~/.config/iterm2/"

# Tell iTerm2 to use the custom preferences in the directory
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true

# Save automatically
defaults write com.googlecode.iterm2 NoSyncNeverRemindPrefsChangesLostForFile -bool true
defaults write com.googlecode.iterm2 NoSyncNeverRemindPrefsChangesLostForFile_selection -int 2

# Set the password manager
defaults write com.googlecode.iterm2 NoSyncPasswordManagerDataSourceName -string "OnePassword"

###############################################################################
# Terminal                                                                    #
###############################################################################

# Import the Afterglow profile (font and colours), then use it for new and startup windows
# open -g -a /System/Applications/Utilities/Terminal.app $HOME/.local/share/chezmoi/mac/prefs/IR_Black.terminal

open -g -a /System/Applications/Utilities/Terminal.app "$HOME/.local/share/chezmoi/macos/prefs/Afterglow.terminal"

defaults write com.apple.terminal "Default Window Settings" -string "Afterglow"
defaults write com.apple.terminal "Startup Window Settings" -string "Afterglow"

# Only use UTF-8 in Terminal.app
defaults write com.apple.terminal StringEncodings -array 4

###############################################################################
# Cyberduck                                                                   #
###############################################################################

if [ -e /Applications/Cyberduck.app ]; then
    defaults write ch.sudo.cyberduck browser.disconnect.bookmarks.show -bool true
fi

###############################################################################
# Transmission                                                                #
###############################################################################

if [ -e /Applications/Transmission.app ]; then
    # Use `~/Downloads/Torrents` to store incomplete downloads
    defaults write org.m0k.transmission UseIncompleteDownloadFolder -bool true
    defaults write org.m0k.transmission IncompleteDownloadFolder -string "$HOME/Downloads/Torrents"

    # Don’t prompt for confirmation before downloading
    defaults write org.m0k.transmission DownloadAsk -bool false

    # Trash original torrent files
    defaults write org.m0k.transmission DeleteOriginalTorrent -bool true

    # Hide the donate message
    defaults write org.m0k.transmission WarningDonate -bool false

    # Hide the legal disclaimer
    defaults write org.m0k.transmission WarningLegal -bool false
fi

###############################################################################
# Hazel                                                                       #
###############################################################################

if [ -e "$HOME/Applications/Hazel.app" ] || [ -e /Applications/Hazel.app ]; then
    # Trash: delete files that have been in the Trash for more than a week
    defaults write com.noodlesoft.Hazel TrashPurgeOldFiles -bool true
    defaults write com.noodlesoft.Hazel TrashMaximumFileAge -string "1 w"

    # Trash: keep it under 1 GB, leaving oversized files as they are
    defaults write com.noodlesoft.Hazel TrashMaintainMaxSize -bool true
    defaults write com.noodlesoft.Hazel TrashMaximumSize -string "1 GB"
    defaults write com.noodlesoft.Hazel TrashOversizeFileBehavior -bool true

    # Turn on App Sweep, which offers to remove an app's support files when it's trashed
    defaults write com.noodlesoft.Hazel TrashUninstallApps -bool true
fi

killall Dock Finder SystemUIServer
