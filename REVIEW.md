# Review

## Fix

- [ ] **Dockhand listens on every interface**: `docker-services/compose.yaml.tmpl` publishes `3000:3000`, so colima's forwarder listens on `*:3000` (checked with `lsof`), and Dockhand has `/var/run/docker.sock` mounted. Anyone on the same network can reach a Docker control UI, which means root in the VM and access to the home folder colima mounts. Bind it to `127.0.0.1:3000:3000` like the Dropshare services
- [ ] **Topgrade never updates Node LTS**: `exact_topgrade.d/node-tls.toml.tmpl` checks `lookPath "nvm"`, but nvm is a shell function and has no binary, so the `Node LTS` command is never written. `chezmoi cat ~/.config/topgrade.d/node-tls.toml` shows only the FIXME block. Check `stat "/opt/homebrew/opt/nvm/nvm.sh"` instead. While you're there: rename the file to `node-lts` and remove the empty `[misc]`/FIXME block
- [ ] **`starship-update` fails lint for the server profile**: `INSTALL_URL` is never used (shellcheck SC2034), and the install line types the URL out again. CI doesn't catch this because the Ubuntu runner has no starship, so `lookPath "starship"` renders the script empty. `scripts/lint.sh server` on the Mac does catch it. Use `"$INSTALL_URL"`, and consider dropping the `lookPath` guard, or stubbing it in lint, so CI checks the script
- [ ] **NAS CA bundle fetched with `--insecure`**: `misc/scripts/nas/update.sh` downloads the file that becomes `/etc/ssl/certs/ca-certificates.crt` without checking TLS. Anyone in the path can swap in their own root CA. Download from `https://curl.se/ca/cacert.pem` with verification on. If the NAS's current bundle is too old for that, check the file against the published `.sha256` before installing it
- [ ] **`~/.docker/daemon.json` does nothing under colima**: the networks colima has created use `172.17/16` and `172.18/16`, not the `10.10.0.0/16` pool. Colima's daemon reads the `docker:` key in its own `colima.yaml`, which is currently `{}`. Move `default-address-pools` there (for example, via a managed `~/.colima/_templates/default.yaml`) and drop `dot_docker/daemon.json`
- [ ] **The colima home only works because of a hand-made symlink**: on work, fish sets `COLIMA_HOME=/Volumes/Workspace/.colima`, but the `colima` brew service doesn't read fish config, so it uses `~/.colima`. They match only because `~/.colima` was symlinked to `/Volumes/Workspace/.colima` by hand. On a new work Mac you'd get two colima instances, and `~/.ssh/config` would include the wrong `ssh_config`. Manage the link in chezmoi (a work-only `symlink_dot_colima.tmpl`) and drop `02-work.fish`'s `COLIMA_HOME`
- [ ] **Server topgrade firmware config contradicts itself**: `firmware.toml.tmpl` disables the `firmware` step but also sets `[firmware] upgrade = false` ("just check and display"). Pick one: remove the disable to get the check, or remove the `[firmware]` table

## Tidy

- [ ] `01-setup.toml` disables `mas` on every machine ("Not an admin user"), which makes `mas.toml.tmpl` (work only) redundant. Keep whichever matches intent
- [ ] `functions/kubectl.fish` runs `kubecolor` unconditionally. Fall back to `command kubectl` when it's missing, as `grc.fish` does
- [ ] `macos/defaults.sh` hardcodes `$HOME/.local/share/chezmoi/macos/prefs/Afterglow.terminal`. Use the script's own folder (`$(dirname "$0")/prefs`), as `install.sh` does with `chezmoi source-path`. The keep-alive comment still says `osx.sh`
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
