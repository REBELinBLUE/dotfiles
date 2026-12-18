# Repo review: open items

Review done 2026-12-18 by Opus 5.5.

No secrets found in tracked files or git history.

## Improvements

- [ ] **iTerm plist drift**: iTerm rewrites `~/.config/iterm2/com.googlecode.iterm2.plist`, so it keeps diverging from the source and needs `chezmoi re-add`. Manage it as a symlink into the source dir (`symlink_com.googlecode.iterm2.plist.tmpl` containing `{{ .chezmoi.sourceDir }}/../path/to/plist`, with the real file kept outside `home/` or ignored) so iTerm writes straight into the repo.

## Suggested additions

Checked 2026-12-14 against `chezmoi unmanaged` on the work Mac.

- [ ] **`~/.local/bin/kubectl-*`** (16 fish scripts, e.g. `kubectl-uat` = `kubectl --context=nonprod --namespace=uat $argv`): they're kubectl plugins, so `kubectl uat …` and `kubectl plugin list` rely on them being files; a fish function or abbreviation would break that. Add them as they are (`chezmoi add ~/.local/bin/kubectl-*`, landing in `private_dot_local/private_bin/executable_kubectl-*`) and add `.local/bin/kubectl-*` to a "work machine only" section in `.chezmoiignore.tmpl` (`{{ if ne .machine "work" }}`).
- [ ] **`~/.docker/daemon.json`**: `default-address-pools` (`10.10.0.0/16`, size 24), awkward to rediscover when Docker networks clash with a VPN. Add as `dot_docker/daemon.json`; `.docker/` is already ignored off macOS.
- [ ] **`~/.config/gitup/bookmarks`** (for `brew 'gitup'`, the git-repo-updater CLI): ~160 work repos under `/Volumes/Workspace/<group>/<repo>`. It changes whenever repos are cloned or archived, so rather than tracking the file, rebuild it on demand with `gitup --add /Volumes/Workspace/*/*` (or a work-only `run_onchange` script). Only worth adding as a file if the list is curated by hand.
- [ ] **`~/Library/Services/Claude - {ask,codeHere,send}.workflow`**: Quick Actions; add only if they were made by hand rather than installed by an app.

Checked and not worth adding: VS Code settings (Settings Sync is on), anything with credentials (`.aws/`, `.kube/`, `.vault-token`, `.terraform.d/`, `.config/op/config`, GnuPG keyrings), app-written files (JetBrains, Copilot, 1Password), and history/log files. `~/.local/bin/vaultutil` appears to be copied from a team repo, better kept there. `~/.local/bin/docker-credential-ecr-login-image-registry` locks on `$HOME/bin/aws-vault.lock`, a path from another setup; check it works and that `~/.docker/config.json` uses it before adding.

