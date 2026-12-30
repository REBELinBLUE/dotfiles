#!/usr/bin/env bash

# Settings for apps that aren't part of macOS. Each app's settings are only
# applied when it's installed. macOS's own settings are in defaults.sh

set -euo pipefail

# Quit an app if it's running, so it doesn't write over the settings below
quit_app() {
    if pgrep -xq "$1"; then
        osascript -e "tell application \"$1\" to quit"
        sleep 1
    fi
}

# True if the app is in /Applications or ~/Applications
has_app() {
    [ -e "/Applications/$1.app" ] || [ -e "$HOME/Applications/$1.app" ]
}

# Sandboxed apps only read settings from their container, which macOS creates
# the first time the app runs. Before that, `defaults write` would put them where
# the app never looks, so skip the app and say to open it first.
# $1 is the container's path under ~/Library, $2 the app's name
has_container() {
    if [ -d "$HOME/Library/$1" ]; then
        return 0
    fi
    echo "Skipping $2: open it once, quit it, then run this again" >&2
    return 1
}

###############################################################################
# iTerm 2                                                                     #
###############################################################################

if has_app iTerm; then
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
fi

###############################################################################
# Cyberduck                                                                   #
###############################################################################

if has_app Cyberduck; then
    defaults write ch.sudo.cyberduck browser.disconnect.bookmarks.show -bool true
fi

###############################################################################
# Transmission                                                                #
###############################################################################

if has_app Transmission; then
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

if has_app Hazel; then
    quit_app Hazel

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

###############################################################################
# Shottr                                                                      #
###############################################################################

if has_app Shottr && has_container Containers/cc.ffitch.shottr Shottr; then
    quit_app Shottr

    # Hotkeys: ⌘⇧1 fullscreen, ⌘⇧2 area, ⌘⇧S reopen last, ⌥⌘⇧O OCR
    defaults write cc.ffitch.shottr KeyboardShortcuts_fullscreen -string '{"carbonKeyCode":20,"carbonModifiers":768}'
    defaults write cc.ffitch.shottr KeyboardShortcuts_area -string '{"carbonModifiers":768,"carbonKeyCode":21}'
    defaults write cc.ffitch.shottr KeyboardShortcuts_reopen -string '{"carbonKeyCode":1,"carbonModifiers":768}'
    defaults write cc.ffitch.shottr KeyboardShortcuts_ocr -string '{"carbonKeyCode":31,"carbonModifiers":6400}'

    # After a capture, show the preview; don't copy or save automatically
    defaults write cc.ffitch.shottr afterGrabShow -bool true
    defaults write cc.ffitch.shottr afterGrabCopy -bool false
    defaults write cc.ffitch.shottr afterGrabSave -bool false
    defaults write cc.ffitch.shottr areaCaptureMode -string preview

    # Esc saves the screenshot rather than copying it
    defaults write cc.ffitch.shottr saveOnEsc -bool true
    defaults write cc.ffitch.shottr copyOnEsc -bool false

    # Save to the Desktop as SCR-<date>-<time>, in the format that suits the image
    defaults write cc.ffitch.shottr defaultFolder -string "$HOME/Desktop"
    defaults write cc.ffitch.shottr fileNameTemplate -string "SCR-%Y%m%d-%t"
    defaults write cc.ffitch.shottr saveFormat -string Auto
    defaults write cc.ffitch.shottr downscaleOnSave -bool false

    # Capture
    defaults write cc.ffitch.shottr captureCursor -string auto
    defaults write cc.ffitch.shottr windowShadow -string transparent
    defaults write cc.ffitch.shottr realPixels -bool true
    defaults write cc.ffitch.shottr snappingMode -int 2

    # Editor: red annotations, expandable canvas, keep a history of captures
    defaults write cc.ffitch.shottr defaultColor -string "#FF0C01"
    defaults write cc.ffitch.shottr expandableCanvas -bool true
    defaults write cc.ffitch.shottr historyEnabled -bool true
    defaults write cc.ffitch.shottr thumbnailClosing -string auto

    # Backdrop
    defaults write cc.ffitch.shottr bdrConfig -string '{"blur":0,"colors":"#303A78,#303A78","filepath":"","gradEnd":"-0.33,-0.15","gradStart":"0.5,1.1","gradType":"radial","innerRadius":0,"inset":-1,"isOn":1,"meshType":"grad","minWidth":0,"mode":"image","name":"yellow-purple-pale","noise":0.03,"outerRadius":7.27114898989899,"padding":1,"ratio":0,"seed":18551234,"shadowIntensity":0.619988952020202,"stops":""}'

    # ⌘Q closes the window rather than quitting; show the menu bar icon
    defaults write cc.ffitch.shottr cmdQAction -string close
    defaults write cc.ffitch.shottr showMenubarIcon -int 1
fi

###############################################################################
# Moom                                                                        #
###############################################################################

if has_app Moom; then
    quit_app Moom

    # Application mode and stealth mode, as chosen in Moom's General settings
    defaults write com.manytricks.Moom "Application Mode" -int 1
    defaults write com.manytricks.Moom "Stealth Mode" -bool true

    # Hotkeys: ⌃` for keyboard control, ⌥` for the keyboard menu
    defaults write com.manytricks.Moom "Keyboard Controls" -dict \
        Identifier "Keyboard Controls" "Key Code" -int 50 "Modifier Flags" -int 262401 "Visual Representation" "⌃\`"
    defaults write com.manytricks.Moom "Keyboard Menu" -dict \
        Identifier "Keyboard Menu" "Key Code" -int 50 "Modifier Flags" -int 524576 "Visual Representation" "⌥\`"
    defaults write com.manytricks.Moom "Keyboard Controls Grid" -bool true
    defaults write com.manytricks.Moom "Show Cheat Sheet" -bool true

    # Snap windows to screen edges and corners
    defaults write com.manytricks.Moom Snap -bool true
    defaults write com.manytricks.Moom "Drop Snap" -bool false

    # Mouse controls: don't pop up on hover, use an 8-column grid
    defaults write com.manytricks.Moom Hover -bool false
    defaults write com.manytricks.Moom "Mouse Controls Grid" -bool true
    defaults write com.manytricks.Moom "Mouse Controls Grid: Columns" -int 8

    # Leave a gap between windows
    defaults write com.manytricks.Moom "Grid Spacing" -bool true
    defaults write com.manytricks.Moom "Grid Spacing: Gap" -int 1
fi

###############################################################################
# Dropshare                                                                   #
###############################################################################

# Most of Dropshare's settings, connections included, are stored encrypted, so
# they can't be set here and have to be set up in Dropshare by hand
if has_app "Dropshare 6"; then
    quit_app "Dropshare 6"

    # Name uploads <name>-<10 random characters>, with the file's hash appended to the URL
    defaults write net.mkswap.Dropshare5 filenameConfig -string "%filename%-%random-10%"
    defaults write net.mkswap.Dropshare5 appendFilehash -bool true

    # Convert screen recordings with ffmpeg (linked by run_after_03-dropshare-ffmpeg.sh)
    defaults write net.mkswap.Dropshare5 useFfmpegToConvert -bool true

    # Screen recordings: high quality, show keys pressed and mouse clicks, no audio or webcam
    defaults write net.mkswap.Dropshare5 screenRecordingDefaults -dict \
        gifImage -bool false hqVideo -bool true keyboardKeys -bool true mouseClicks -bool true \
        microphoneAudio -bool false speakerAudio -bool false webcamVideo -bool false

    # No Dock icon, no notification sound, no help tips, no usage data
    defaults write net.mkswap.Dropshare5 showDockIcon -bool false
    defaults write net.mkswap.Dropshare5 notificationSound -bool false
    defaults write net.mkswap.Dropshare5 disableHelp -bool true
    defaults write net.mkswap.Dropshare5 opt_in_app_improvements -bool false
fi

###############################################################################
# LaunchOS                                                                    #
###############################################################################

if has_app LaunchOS; then
    quit_app LaunchOS

    # Open with ⌥Space
    defaults write app.remixdesign.LaunchOS KeyboardShortcuts_launchApp -string '{"carbonModifiers":2048,"carbonKeyCode":49}'

    # No menu bar icon
    defaults write app.remixdesign.LaunchOS MenuBarIcon -string off
    defaults write app.remixdesign.LaunchOS ShowMenubarIcon -bool false

    # Blurred wallpaper background
    defaults write app.remixdesign.LaunchOS BackgroundType -int 0
    defaults write app.remixdesign.LaunchOS GlassMaterial -int 0
    defaults write app.remixdesign.LaunchOS IsBlurWallpaper -bool true

    # Layout, sorting, trackpad gesture and which screen it opens on, as chosen in LaunchOS's settings
    defaults write app.remixdesign.LaunchOS ViewMode -int 0
    defaults write app.remixdesign.LaunchOS SortBy -int 0
    defaults write app.remixdesign.LaunchOS SortOrder -int 0
    defaults write app.remixdesign.LaunchOS ReturnToHome -int 1
    defaults write app.remixdesign.LaunchOS TrackpadGesture -int 2
    defaults write app.remixdesign.LaunchOS LaunchShowOn -int 0
fi

###############################################################################
# Caffeine                                                                    #
###############################################################################

if has_app Caffeine && has_container Containers/net.domzilla.caffeine Caffeine; then
    quit_app Caffeine

    # Turn on at launch, without the launch message
    defaults write net.domzilla.caffeine CAActivateAtLaunch -bool true
    defaults write net.domzilla.caffeine CASuppressLaunchMessage -bool true

    # Turn off when the Mac is put to sleep by hand
    defaults write net.domzilla.caffeine CADeactivateOnManualSleep -bool true

    # Keep apps active, not just the display awake
    defaults write net.domzilla.caffeine CAKeepAppsActive -bool true
fi

###############################################################################
# Yojam                                                                       #
###############################################################################

if has_app Yojam; then
    quit_app Yojam

    # Sync its config (browsers and rules) through iCloud
    defaults write com.yojam.app iCloudSync -bool true

    # Edit the config file in VS Code
    defaults write com.yojam.app configFileEditorBundleId -string com.microsoft.VSCode

    # Don't watch the clipboard for links
    defaults write com.yojam.app clipboardMonitoring -bool false
fi

###############################################################################
# SnippetsLab                                                                 #
###############################################################################

if has_app SnippetsLab && has_container Containers/com.renfei.SnippetsLab SnippetsLab; then
    quit_app SnippetsLab

    # Sync the library through iCloud
    defaults write com.renfei.SnippetsLab "Preferences EnableiCloudSync" -bool true

    # No Dock icon
    defaults write com.renfei.SnippetsLab "Preferences HideDockIcon" -bool true

    # Show notes, in the full (not compact) layout
    defaults write com.renfei.SnippetsLab "Preferences ShowNotes" -bool true
    defaults write com.renfei.SnippetsLab "Preferences CompactMode" -bool false

    # Dusk theme in dark mode, new snippets in Markdown
    defaults write com.renfei.SnippetsLab SLDarkThemeName -string systemDusk
    defaults write com.renfei.SnippetsLab SLDefaultLanguage -string MarkdownLexer

    # Languages offered for snippets
    defaults write com.renfei.SnippetsLab "User ActiveLanguages" -array \
        TextLexer PhpLexer BashLexer JavascriptLexer SwiftLexer MarkdownLexer \
        ObjectiveCLexer PythonLexer HtmlLexer CssLexer TerraformLexer
fi

###############################################################################
# Unclutter                                                                   #
###############################################################################

# Unclutter reads its settings from its group container, not its own domain
unclutter_group="Group Containers/GH83R9Y33Z.group.com.softwareambience.Unclutter"
unclutter_prefs="$HOME/Library/$unclutter_group/Library/Preferences/GH83R9Y33Z.group.com.softwareambience.Unclutter.plist"

if has_app Unclutter && has_container "$unclutter_group" Unclutter; then
    quit_app Unclutter

    # Only the Files panel; no menu bar icon; launch at login
    defaults write "$unclutter_prefs" EnabledPanelsArray -array Files
    defaults write "$unclutter_prefs" HideMenubarIcon -bool true
    defaults write "$unclutter_prefs" LaunchAtStartup -bool true

    # Open the panel by scrolling down at the top of the screen, not with a key, modifier or delay
    defaults write "$unclutter_prefs" PanelOpen_withScroll -bool true
    defaults write "$unclutter_prefs" PanelOpen_withKeyShortcut -bool false
    defaults write "$unclutter_prefs" PanelOpen_withModifierKey -bool false
    defaults write "$unclutter_prefs" PanelOpen_withDelay -bool false

    # Files: folders first
    defaults write "$unclutter_prefs" Files_showFoldersOnTop -bool true

    # Clipboard: keep 10 items, never from 1Password
    defaults write "$unclutter_prefs" ClipboardHistoryLength -int 10
    defaults write "$unclutter_prefs" ClipboardFilteredAppDataArray \
        '({APP_PATH="/Applications/1Password.app";BUNDLE_ID="com.1password.1password";})'

    # Automation off
    defaults write "$unclutter_prefs" Automation_isDisabled -bool true
fi

###############################################################################
# CapyBar                                                                     #
###############################################################################

if has_app CapyBar; then
    quit_app CapyBar

    # Capybara menu bar icon, and don't show apps that aren't running
    defaults write app.capybar.CapyBar menuBarIcon -string capybara
    defaults write app.capybar.CapyBar showsNotRunningApps -bool false

    # Show VPN status, and hide newly detected apps by default
    defaults write app.capybar.CapyBar showsVPNStatus -bool true
    defaults write app.capybar.CapyBar hideNewApps -bool true

    # Toggle with ⌘.
    defaults write app.capybar.CapyBar hotkey -dict key -string "." keyCode -int 47 modifiers -int 8

    # Don't check for updates or offer to add a login item
    defaults write app.capybar.CapyBar checksForUpdates -bool false
    defaults write app.capybar.CapyBar loginItemOffered -bool true
fi
