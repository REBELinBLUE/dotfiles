# Vorssaint: which apps it could replace

[Vorssaint](https://github.com/vorssaint/vorssaint-utils) is a free, open source (GPL-3.0) menu bar app that bundles many Mac utilities: sound, system monitoring, window management, clipboard, screenshots, keep awake, display control and more. This compares it with the apps installed by the Brewfiles, to see what it could replace. It was checked in December 2026 against Vorssaint's README. It hasn't been tried yet.

- Needs Apple silicon and macOS 14 or later
- Installed with `cask 'vorssaint'`
- Asks for Accessibility, Screen Recording, Full Disk Access and Automation, depending on which features are turned on. On a managed Mac these may need approving
- One app doing the job of several means that if it breaks, all those features stop at once. Reviews say some modules are weaker than the dedicated apps they replace

## Could replace

| App | Vorssaint feature | Notes |
| --- | --- | --- |
| Caffeine | Keep awake | Does more: timer, lid closed, or while certain apps, power or external displays are present |
| MonitorControl | Displays | Per-display brightness, using hardware control where supported, dimming below a monitor's minimum, monitor speaker volume |
| Shottr | Screenshot, Copy text from screen, Color picker | Area, window and scrolling capture, annotation, pinning, OCR. `macos/apps.sh` sets Shottr's hotkeys, which would need setting again in Vorssaint |
| Taphouse | Homebrew manager | Homebrew is managed through the Brewfiles, so a GUI may not be needed at all |

## Partly covered

These are worth trying, but don't remove them yet.

| App | Vorssaint overlap | Missing |
| --- | --- | --- |
| Moom | Window layout: snapping, moving between displays, restoring positions | Saved custom layouts and grid resizing aren't mentioned |
| Alfred | Command Bar (apps, files, clipboard, snippets, calculator, scripts), Clipboard history, Text snippets | Alfred workflows. Clipboard history and text expansion would only replace those parts of Alfred, and Alfred stays for everything else |
| LaunchOS | Command Bar, Quick panel, Radial menu | A Launchpad-style grid of apps |
| OnyX | Cleaner (caches, logs, leftovers) | OnyX's system maintenance and hidden settings |

## Not replaced

- **Unclutter**: Vorssaint's Shelf is a temporary place to park files while dragging, like Yoink or Dropover. It isn't a permanent folder you can browse in Finder, which is how Unclutter's files are used. Scratchpad covers notes, but the README doesn't say where it stores them
- **SnippetsLab**: a code snippet library, with folders, tags, syntax highlighting and sync. Vorssaint's Text snippets are text expansion, which overlaps with Alfred's snippets rather than SnippetsLab
- **Dropshare**: Vorssaint can share screenshots and recordings with expiring links, but Dropshare uploads to my own SFTP server (`docker-services/compose.yaml.tmpl`)
- **Handy**: offline speech-to-text dictation. Vorssaint's Microphone tools only choose the input, set its level and mute it, and its text recognition (OCR) reads text on screen. It doesn't transcribe speech
- **Disbar**: Vorssaint doesn't mention hiding the macOS 27.3 menu bar indicator
- **Yojam** (browser picker), **DaisyDisk**, **Keka**, **Hazel**, **MuteMe-Client** (hardware mute button), **InYourFace**: no equivalent

## If switching

Try it for a while before removing anything, starting with Caffeine, MonitorControl and Shottr. To drop an app it replaces:

1. Remove its `cask` from `.chezmoitemplates/all.Brewfile` and add it to `remove.brew` in `.chezmoidata/remove.yaml`
2. Remove its section from `macos/apps.sh` (Shottr and Caffeine have one) and from that script's list in the README
3. Add Vorssaint's own settings to `macos/apps.sh` if any are worth keeping. It's likely to be sandboxed, so check whether it needs `has_container`
