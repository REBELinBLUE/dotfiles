# Setting up Hazel rules

Hazel is installed by `all.Brewfile`, but its rules aren't managed by chezmoi. Hazel names each folder's rules file after the folder's inode number (`~/Library/Application Support/Hazel/<device>-<inode>.hazelrules`), which is different on every machine, and the files are binary.

Instead, each watched folder uses Hazel's Rule Sync with a file in iCloud Drive, under `~/Library/Mobile Documents/com~apple~CloudDocs/Hazel/`:

| Sync file                      | Folder                             |
| ------------------------------ | ---------------------------------- |
| `Downloads.hazelrules`         | `~/Downloads`                      |
| `Dropshare.hazelrules`         | `~/Dropshare`                      |
| `DiagnosticReports.hazelrules` | `~/Library/Logs/DiagnosticReports` |

`Old/` holds rules that are no longer used.

Hazel keeps synced rules up to date in both directions, so a change made on one machine shows up on the others.

## On a new machine

1. Wait for iCloud Drive to finish downloading the `Hazel` folder. If the files show a cloud icon in Finder, right-click the folder and choose **Download Now**.
2. Open Hazel and enter the licence.
3. For each folder in the table:
   1. Click **+** under the folder list and add the folder. `~/Library` is hidden in the file picker: press ⌘⇧G and type the path.
   2. Open the gear menu below the rules list and choose **Rule Sync Options…**.
   3. Choose **Use existing file** and select the folder's sync file.
4. Check that the rules appear for each folder.

This has to be done by hand: Hazel has no command-line or AppleScript way to attach a sync file.

## Trash settings

`macos/defaults.sh` sets these in Hazel's **Settings → Trash**:

- Delete files that have been in the Trash for more than 1 week
- Keep the Trash under 1 GB, leaving oversized files as they are (they're still deleted after a week)
- Delete files normally, not securely (Hazel's default; shredding does nothing on an SSD anyway)
- App Sweep on, with multi-user sweep (Hazel's default)

Quit Hazel before running `macos/defaults.sh`, or it may write over the new values when it next saves its settings. If you set them by hand instead, match the list above.

## Adding a new folder

1. Add the folder in Hazel and create its rules.
2. Open the gear menu, choose **Rule Sync Options…**, choose **Set up new sync file**, and save it in the iCloud Drive `Hazel` folder as `<Folder name>.hazelrules`.
3. Add it to the table above.
