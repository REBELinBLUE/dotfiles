# Repo review: open items

Review done 2026-12-18 by Opus 5.5.

No secrets found in tracked files or git history.

## Improvements

- [ ] **iTerm plist drift**: iTerm rewrites `~/.config/iterm2/com.googlecode.iterm2.plist`, so it keeps diverging from the source and needs `chezmoi re-add`. Manage it as a symlink into the source dir (`symlink_com.googlecode.iterm2.plist.tmpl` containing `{{ .chezmoi.sourceDir }}/../path/to/plist`, with the real file kept outside `home/` or ignored) so iTerm writes straight into the repo.

## Suggested additions

Checked 2026-12-14 against `chezmoi unmanaged` on the work Mac.

- [ ] **`~/.local/bin/kubectl-*`** (16 fish scripts, e.g. `kubectl-uat` = `kubectl --context=nonprod --namespace=uat $argv`): they're kubectl plugins, so `kubectl uat …` and `kubectl plugin list` rely on them being files; a fish function or abbreviation would break that. Add them as they are (`chezmoi add ~/.local/bin/kubectl-*`, landing in `private_dot_local/private_bin/executable_kubectl-*`) and add `.local/bin/kubectl-*` to a "work machine only" section in `.chezmoiignore.tmpl` (`{{ if ne .machine "work" }}`).
- [ ] **`~/.myclirc`**: the only changed setting is `table_format = ascii` (everything else is mycli's default or a newer setting left at its default; `[favorite_queries]` is empty). `[alias_dsn]` has 14 connections (incl. `nonprod_root`, `sec_root`), all with passwords in the DSN, so it can't be committed as is. Options:
  - Template it from 1Password: `dot_myclirc.tmpl` with `[main] table_format = ascii`, and the `[alias_dsn]` section inside `{{ if .secrets.onePasswordInstalled }}` with each line as `nonprod = {{ onepasswordRead .secrets.mycliNonprodDsn .secrets.onePasswordAccount }}` (or keep the DSN without the password in the template and read only the password). Add the `op://` references to `[data.secrets]` in `.chezmoi.toml.tmpl`, and ignore `.myclirc` outside the work machine. As a templated file chezmoi owns it, so new aliases go in the template, not the live file.
  - Or keep connections out of the file: a two-line `dot_myclirc` with just `table_format = ascii`, and passwords from mycli's `password_sources` (keychain via `use_keyring`, Vault, or a mysql login path) so the DSNs carry no passwords.
  - Either way, `~/.myclirc` is currently `rwxr-xr-x`: `chmod 600` (chezmoi would apply this as `private_dot_myclirc`).
- [ ] **`~/.config/pgcli/config`**: now has an `[alias_dsn]` section like `~/.myclirc` (13 aliases, passwords in the DSNs; the replica's is left out and prompted for). Otherwise it's pgcli's default. Same options as `.myclirc`: template the aliases from 1Password on the work machine only, or leave it unmanaged. It's already `chmod 600`.
- [ ] **`~/.docker/daemon.json`**: `default-address-pools` (`10.10.0.0/16`, size 24), awkward to rediscover when Docker networks clash with a VPN. Add as `dot_docker/daemon.json`; `.docker/` is already ignored off macOS.
- [ ] **`~/.config/gitup/bookmarks`** (for `brew 'gitup'`, the git-repo-updater CLI): ~160 work repos under `/Volumes/Workspace/<group>/<repo>`. It changes whenever repos are cloned or archived, so rather than tracking the file, rebuild it on demand with `gitup --add /Volumes/Workspace/*/*` (or a work-only `run_onchange` script). Only worth adding as a file if the list is curated by hand.
- [ ] **`~/Library/Services/Claude - {ask,codeHere,send}.workflow`**: Quick Actions; add only if they were made by hand rather than installed by an app.

Checked and not worth adding: VS Code settings (Settings Sync is on), anything with credentials (`.aws/`, `.kube/`, `.vault-token`, `.terraform.d/`, `.config/op/config`, GnuPG keyrings), app-written files (JetBrains, Copilot, 1Password), and history/log files. `~/.local/bin/vaultutil` appears to be copied from a team repo, better kept there. `~/.local/bin/docker-credential-ecr-login-image-registry` locks on `$HOME/bin/aws-vault.lock`, a path from another setup; check it works and that `~/.docker/config.json` uses it before adding.

