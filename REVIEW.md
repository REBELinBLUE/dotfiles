# Review

## Tidy

- [ ] `functions/kubectl.fish` runs `kubecolor` unconditionally. Fall back to `command kubectl` when it's missing, as `grc.fish` does
- [ ] `run_onchange_after_load-launchagents.sh.tmpl` is the only script without a number prefix
- [ ] `all.Brewfile`: the `stern` comment is separated from `brew 'stern'` by a blank line, and `brew "kubernetes-cli" # kubectl?` has a stale comment

## App settings for `macos/apps.sh`

- [ ] **Alfred**: the sync folder (`syncfolder` in `com.runningwithcrayons.Alfred-Preferences`) is empty, so workflows, snippets, hotkeys and themes only exist on this machine. Set **Alfred → Advanced → Syncing** to a folder in iCloud Drive (as with the Hazel rules), then have `apps.sh` set `syncfolder` so a new machine picks everything up. Document the setup in `docs/` like `docs/hazel.md`
- [ ] **Keka**: it saves every setting whether or not it was changed, so it's hard to tell what was chosen. Hiding the Dock icon (`AppearanceShowDockIcon`) and ZIP as the default format (`DefaultFormat`) look deliberate and could be added. Keka is sandboxed, so it needs `has_container`
- [ ] **Dash**: check whether its own sync folder setting would carry docsets and settings between machines, rather than downloading docsets by hand

## Not worth adding

- **MonitorControl**: every setting is keyed by a monitor's serial number, so nothing carries over to another machine
- **Kaleidoscope, DaisyDisk, Taphouse, ImageOptim**: only window positions, recent documents and launch counts
- **Things, Fantastical, Cardhop**: sync their own settings through their accounts
- **VS Code, PhpStorm, IntelliJ IDEA, DataGrip**: have their own settings sync
- **Ghostty**: already managed by chezmoi (`com.mitchellh.ghostty/config.ghostty`)
- **Dropshare's connections and most of its other settings**: stored encrypted, so they have to be set up in the app

## Check

- [ ] Run `macos/apps.sh` on this machine and check each app still shows the same settings afterwards, especially Unclutter (written straight to its group container file) and the LaunchOS and Moom values whose meaning wasn't checked against the apps' settings screens
- [ ] Check the Hazel menu labels in `docs/hazel.md` (**Rule Sync Options…**, **Use existing file**, **Set up new sync file**) against Hazel 6, and whether `Old/` in the iCloud Drive `Hazel` folder really holds unused rules
