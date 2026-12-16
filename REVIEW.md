# Repo review: open items

Review done 2026-12-09 by Opus 5.5.

No secrets found in tracked files or git history.

## High

- [ ] **`macos/key.sh` wipes the YubiKey with no prompt, and is broken**
  Executable, and first real action is `ykman openpgp reset -f` (line 10). `KEYID` never set (line 53 commented) so `gpg --edit-key $KEYID` runs empty. `no-greating` typo (line 36) makes gpg error. `unset $GNUPGHOME` (line 133) should be `unset GNUPGHOME`. `sudo cp -avi $GNUPGHOME ~/Scratch` (line 95) misses the `.asc` exports written to cwd, so line 136 finds nothing.
  Fix: `chmod -x`, add a confirmation or `exit 1` guard before the reset, fix typo/unset/KEYID.

- [ ] **Migrate from GPG Suite (MacGPG2) to Homebrew `gnupg`** (`home/executable_dot_wakeup.tmpl:3-5`, `home/private_dot_gnupg/private_gpg-agent.conf:3`, `run_onchange_after_99-gpgconf-restart.sh.tmpl`)
  The two-installs problem is gone: Homebrew `gnupg` only came in via `poppler` → `gpgme`, removed in `1f02241` (2026-12-16), so MacGPG2 2.2.41 is the only GnuPG. But GnuPG 2.2 is end of life (believed EOL end of 2024) and GPG Suite is still on it. GPG Suite isn't in the Brewfiles either (`cask 'gpg-suite-no-mail'` commented out, `all.Brewfile:466`), so a fresh Mac gets no GnuPG at all.
  Migration:
  - Brewfile: add `brew 'gnupg'` and `brew 'pinentry-mac'` under `# Yubikey`. The commented `brew 'pinentry'` (`all.Brewfile:314`) can be deleted: it's the terminal pinentry, left over from `a7d2d42` in old-dotfiles (2020-08-27) where `pinentry-mac` was meant to be dropped.
  - `gpg-agent.conf`: `pinentry-program /opt/homebrew/bin/pinentry-mac`. While there, fix the "cache PIN" comment (the TTLs cover passphrases, not the card PIN).
  - `.wakeup`: switch the three MacGPG2 paths to `/opt/homebrew/bin/gpgconf` and `/opt/homebrew/bin/gpg`.
  - `run_onchange_after_99-gpgconf-restart.sh.tmpl`: `gpgconf=/opt/homebrew/bin/gpgconf` (currently exits silently if the MacGPG2 path is missing).
  - `conf.d/01-macos.fish:48-49`: drop `/usr/local/MacGPG2/bin` from `PATH`, and the commented MacGPG2 `MANPATH` line (`:96`). Remove the dead `gpgconf --launch` block in `config.fish:38-40`.
  - `scdaemon.conf`: check the card works with Homebrew's scdaemon; consider dropping `reader-port` (name changes with enabled YubiKey interfaces).
  - Uninstall GPG Suite properly (its uninstaller, not just deleting the app) so the `org.gpgtools.*` launchd jobs and `/usr/local/bin/gpg` → MacGPG2 symlink go. Keyrings in `~/.gnupg` are shared, so no key migration needed. Delete stray `~/.gnupg/gpg-agent.conf.bak` and `pinentry-ide.sh`.
  - Test with the YubiKey plugged in: `gpg --card-status`, then sign and decrypt something.

## Medium

- [ ] **Git aliases that can delete work** (`home/private_dot_config/private_git/config.tmpl`)
  - `wash` (line 236): starts with `git reset --hard HEAD`, discarding uncommitted changes; `git branch | grep -v '^*'` keeps `+ ` lines (branches in other worktrees), then `git branch -D +` errors; also force-deletes every unmerged branch. Use `git for-each-ref --format='%(refname:short)' refs/heads | grep -vxE 'main|master' | xargs git branch -d`.
  - `done` (line 239): force-deletes `@{-1}` even when already on main. Capture current branch, refuse on main/master, use `-d`.

- [ ] **`worktree` script** (`home/private_dot_local/private_bin/executable_worktree.tmpl`)
  - `remove` with a path relative to the repo root skips `sync_back_includes` (line 562), so changed `.envrc` etc. are lost. Resolve the path from `git worktree list --porcelain` first.
  - `move -f x y` takes `-f` as the path (`cmd_move`, lines 493-509; completion offers `-f`). Parse options like `cmd_remove` does.
  - No check for a bare `.bare` setup (`repo_root`, lines 170-180), so in a normal clone it creates worktrees inside the working tree. Require `basename "$common_dir"` = `.bare`.
  - Stale comment at `completions/worktree.fish:1` ("worktree function (scripts/worktree.sh)"; it's now `~/.local/bin/worktree`). The earlier `--from=` vs `--from <ref>` mismatch couldn't be confirmed: the completion now uses `-l from -r` and handles `--from <ref>` itself.

- [ ] **`00-defaults.fish` sets a locale the server may not have** (`conf.d/00-defaults.fish:3-5`)
  The macOS-only parts (Homebrew, `nvm_prefix`, `EDITOR`) have moved to `01-macos.fish`, which is ignored off macOS. `en_GB.UTF-8` is still set everywhere and may not be generated on the server.
  Fix: only set it if `locale -a` lists it, or move it to `01-macos.fish` / `01-server.fish`.

## Low

- [ ] **Composer token visible in `ps`** (`dot_composer/modify_private_auth.json.tmpl:9`): `--arg token` puts it on jq's command line. Export it and use `env.TOKEN` in jq.
- [ ] **Git config**:
  - `pl` (line 198) hardcodes `master` for submodules.
- [ ] **`sleepnas`** (`executable_sleepnas.tmpl:4`): `ssh nas "sudo halt &"` can fail silently; use `ssh -t nas sudo poweroff`.
- [ ] **`php-switch`** (`executable_php-switch.tmpl:8-10`): no argument writes an empty `~/.php_version`.
- [ ] **1Password `plugins.sh`** (`config.fish:42-43`) would override `functions/aws.fish` if an aws plugin were ever added.
- [ ] **`fish_plugins.tmpl`**: fisher rewrites it, expect drift.

## Not yet managed: suggested additions

Checked 2026-12-14 against `chezmoi unmanaged` on the work Mac.

- [ ] **`~/.local/bin/kubectl-*`** (16 fish scripts, e.g. `kubectl-uat` = `kubectl --context=nonprod --namespace=uat $argv`): they're kubectl plugins, so `kubectl uat …` and `kubectl plugin list` rely on them being files; a fish function or abbreviation would break that. Add them as they are (`chezmoi add ~/.local/bin/kubectl-*`, landing in `private_dot_local/private_bin/executable_kubectl-*`) and add `.local/bin/kubectl-*` to a "work machine only" section in `.chezmoiignore.tmpl` (`{{ if ne .machine "work" }}`).
- [ ] **`~/.myclirc`**: the only changed setting is `table_format = ascii` (everything else is mycli's default or a newer setting left at its default; `[favorite_queries]` is empty). `[alias_dsn]` has 14 connections (incl. `nonprod_root`, `sec_root`), all with passwords in the DSN, so it can't be committed as is. Options:
  - Template it from 1Password: `dot_myclirc.tmpl` with `[main] table_format = ascii`, and the `[alias_dsn]` section inside `{{ if .secrets.onePasswordInstalled }}` with each line as `nonprod = {{ onepasswordRead .secrets.mycliNonprodDsn .secrets.onePasswordAccount }}` (or keep the DSN without the password in the template and read only the password). Add the `op://` references to `[data.secrets]` in `.chezmoi.toml.tmpl`, and ignore `.myclirc` outside the work machine. As a templated file chezmoi owns it, so new aliases go in the template, not the live file.
  - Or keep connections out of the file: a two-line `dot_myclirc` with just `table_format = ascii`, and passwords from mycli's `password_sources` (keychain via `use_keyring`, Vault, or a mysql login path) so the DSNs carry no passwords.
  - Either way, `~/.myclirc` is currently `rwxr-xr-x`: `chmod 600` (chezmoi would apply this as `private_dot_myclirc`).
- [ ] **`~/.docker/daemon.json`**: `default-address-pools` (`10.10.0.0/16`, size 24), awkward to rediscover when Docker networks clash with a VPN. Add as `dot_docker/daemon.json`; `.docker/` is already ignored off macOS.
- [ ] **`~/Library/Services/Claude - {ask,codeHere,send}.workflow`**: Quick Actions; add only if they were made by hand rather than installed by an app.
- [ ] **`~/.config/gitup/bookmarks`**: only if GitUp is still in use.

Checked and not worth adding: `~/.config/pgcli/config` (identical to pgcli 4.7.1's default), VS Code settings (Settings Sync is on), anything with credentials (`.aws/`, `.kube/`, `.vault-token`, `.terraform.d/`, `.config/op/config`, GnuPG keyrings), app-written files (`.gnupg/pinentry-ide.sh`, JetBrains, Copilot, 1Password), and history/log files. `~/.local/bin/vaultutil` appears to be copied from a team repo, better kept there. `~/.local/bin/docker-credential-ecr-login-image-registry` locks on `$HOME/bin/aws-vault.lock`, a path from another setup; check it works and that `~/.docker/config.json` uses it before adding.

