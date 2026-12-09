# Repo review: open items

Review done 2026-12-09. Already fixed: Docker modify script on fresh machines and its darwin guard, docker-login darwin guard.

No secrets found in tracked files or git history.

## High

- [ ] **SSH `Host *` weakens every host** (`home/private_dot_ssh/config.tmpl:1-6`)
  `ForwardAgent yes` forwards the 1Password agent to every host (root there can use your keys while connected). `StrictHostKeyChecking no` accepts changed host keys silently (no MITM protection). Being first, nothing can override it (first match wins), so per-host `ForwardAgent` lines do nothing. Also applied on the Linux server profile.
  Fix: move `Host *` to the end, use `StrictHostKeyChecking accept-new`, set `ForwardAgent yes` only on the hosts that need it (node-*, master).

- [ ] **Colima `Include` inside `Host node-3`** (`home/private_dot_ssh/config.tmpl:78-80`)
  An `Include` inside a Host block is conditional, so colima's entries are only seen when connecting to node-3.
  Fix: put `Include ~/.colima/ssh_config` at the top of the file, before any `Host`.

- [ ] **`authorized_keys` applied on macOS** (`home/private_dot_ssh/modify_private_authorized_keys`)
  Meant for Linux servers, but not ignored on darwin. Grants login to the Mac if Remote Login is ever turned on.
  Fix: add `.ssh/authorized_keys` to a darwin block in `home/.chezmoiignore.tmpl`.

- [ ] **`macos/key.sh` wipes the YubiKey with no prompt, and is broken**
  Executable, and first real action is `ykman openpgp reset -f` (line 10). `KEYID` never set (line 53 commented) so `gpg --edit-key $KEYID` runs empty. `no-greating` typo (line 36) makes gpg error. `unset $GNUPGHOME` (line 133) should be `unset GNUPGHOME`. `sudo cp -avi $GNUPGHOME ~/Scratch` (line 95) misses the `.asc` exports written to cwd, so line 136 finds nothing.
  Fix: `chmod -x`, add a confirmation or `exit 1` guard before the reset, fix typo/unset/KEYID.

- [ ] **Fresh Mac can't bootstrap: 1Password needed before Homebrew** (`install.sh:25`, `README.md:15`, composer/ngrok/asciinema/dropshare templates)
  `onepasswordRead` runs at template render time, before any script, and `op` comes from the Brewfile.
  Options: have `install.sh` install `1password` + `1password-cli` and wait for sign-in before `chezmoi init`; or gate secret templates behind a flag / `lookPath "op"`. Document it in the README.

- [ ] **Two GnuPG installs; wakeup restarts the wrong one** (`home/executable_dot_wakeup.tmpl:3-5`, `home/private_dot_gnupg/private_gpg-agent.conf:3`, `run_onchange_after_gpg.sh.tmpl`)
  `gpg` on PATH is Homebrew 2.5, but wakeup and `pinentry-program` use MacGPG2 2.2. Neither GPG Suite nor `pinentry-mac` is in the Brewfile (only curses `pinentry`), so a fresh Mac has no working PIN entry.
  Fix: pick one. For brew: add `pinentry-mac`, set `pinentry-program /opt/homebrew/bin/pinentry-mac`, wakeup uses `/opt/homebrew/bin/gpgconf --kill gpg-agent` then `--launch gpg-agent`, and update the gpg onchange script path.

## Medium

- [ ] **`cp`/`mv`/`rm` wrappers run in non-interactive fish** (`home/private_dot_config/fish/functions/{cp,mv,rm}.fish`)
  `fish -c 'cp a b' </dev/null` prompts, returns 1 and skips the overwrite, so scripts and tools using the login shell silently fail.
  Fix: `if status is-interactive; command cp -iv $argv; else; command cp $argv; end`.

- [ ] **`ls` wrapper mangles names in pipes** (`functions/ls.fish:8`, same in `dir.fish:8`)
  GNU ls `-F` classifies even when not a tty, so `for f in (ls)` / `ls | xargs` get `name*` and `dir/`. `-G` is `--no-group` in GNU ls, not colour.
  Fix: `--classify=auto` instead of `-F`, drop `-G` and the redundant `path "."` default.

- [ ] **marks.fish issues** (`conf.d/marks.fish`)
  - `sed -i=''` (lines 53, 103) becomes `-i=` and GNU sed writes a `~/.sdirs=` backup. Use `sed -i` or rewrite with `string match -v`.
  - About 50ms of 110ms startup: `_update_completions` (line 186) spawns ~10 processes; `touch` (line 32) every start.
  - Completions only ever added, so deleted bookmarks still complete.
  - `_valid_bookmark` (line 164) `[ $bookmark=$argv[1] ]` is always true; `cut -f2 -d _` truncates `my_proj`.
  - `list_bookmarks` awk `/DIR_.+/` matches any env line containing `DIR_`.
  Fix: parse in-process, e.g. `set -l marks (string match -rg '^export DIR_(\w+)=' < $SDIRS)`, `complete -e -c g; complete -c g -fa "$marks"`, `test -e $SDIRS; or touch $SDIRS`.

- [ ] **Git aliases that can delete work** (`home/private_dot_config/private_git/config`)
  - `wash` (line 233): `git branch | grep -v '^*'` keeps `+ ` lines (branches in other worktrees), then `git branch -D +` errors; also force-deletes every unmerged branch. Use `git for-each-ref --format='%(refname:short)' refs/heads | grep -vxE 'main|master' | xargs git branch -d`.
  - `done` (line 236): force-deletes `@{-1}` even when already on main. Capture current branch, refuse on main/master, use `-d`.

- [ ] **`worktree` script** (`home/private_dot_local/private_bin/executable_worktree.tmpl`)
  - `remove` with a path relative to the repo root skips `sync_back_includes` (line 561), so changed `.envrc` etc. are lost. Resolve the path from `git worktree list --porcelain` first.
  - `move -f x y` takes `-f` as the path (lines 493-509; completion offers `-f`). Parse options like `cmd_remove` does.
  - No check for a bare `.bare` setup (lines 170-180), so in a normal clone it creates worktrees inside the working tree. Require `basename "$common_dir"` = `.bare`.
  - Completion declares `--from=` style but script only accepts `--from <ref>`. Stale comment at `completions/worktree.fish:1`.

- [ ] **`macos/shells.sh` can never work**
  `sudo echo X >> /etc/shells` (lines 25-27) redirects as the user. SIP check (line 17) is wrong: `/etc/shells` isn't SIP-protected. Appends duplicates. Not called from `install.sh` or documented.
  Fix: drop the SIP check, `grep -qxF "$p" /etc/shells || echo "$p" | sudo tee -a /etc/shells`, then `chsh -s "$FISHPATH"`.

- [ ] **`macos/defaults.sh` stops partway on a fresh Mac** (lines 162-165, 283)
  `PlistBuddy Set` fails when the key or plist doesn't exist yet; `set -e` skips the rest. `killall Dock Finder SystemUIServer` fails if one isn't running.
  Fix: `Set ... || Add ...`, `killall ... || true`.

- [ ] **Global git ignore hides real files** (`home/private_dot_config/private_git/ignore:15-30`)
  `*.sql`, `*.jar` (incl. `gradle-wrapper.jar`), `*.zip`, `*.gz`, `*.phar`, `*.log`. Keep only OS/editor junk globally.

- [ ] **nvm-lts records success after a failed install** (`run_onchange_after_nvm-lts.sh.tmpl:6-20`)
  No `-e`; a failed `nvm install` still creates `~/.nvm/default -> versions/node/N/A` and is never retried.
  Fix: `nvm install --lts --latest-npm || exit 1`, check `nvm version default` isn't `N/A` before `ln`. Consider the same for `brew-bundle` and `krewfile` which swallow failures with `|| echo`.

- [ ] **`00-exports.fish` not templated but deployed on Linux** (`conf.d/00-exports.fish:9-11, 15-18, 31`)
  Sets `HOMEBREW_PREFIX`, `nvm_prefix`, `en_GB.UTF-8` locale (may not exist on server), `EDITOR=code -w` on console logins.
  Fix: wrap macOS parts in `if test (uname) = Darwin`, or make it a `.tmpl`.

- [ ] **`SSH_AUTH_SOCK` overrides a forwarded agent** (`00-exports.fish:24-26`)
  Add `and not set -q SSH_CONNECTION`.

- [ ] **`dot_dircolors` has no modern TERM entries** (lines 30-69)
  tmux, Ghostty, kitty, alacritty, wezterm get empty `LS_COLORS`. Add `TERM *color*`, `TERM tmux*`, `TERM xterm*`, `TERM alacritty`, `TERM wezterm`, `COLORTERM ?*`.

## Low

- [ ] **brew-bundle hash uses raw template** (`run_onchange_after_brew-bundle.sh.tmpl:3`): switching `machine` doesn't re-run. Use `{{ includeTemplate "dot_brewfile.tmpl" . | sha256sum }}`.
- [ ] **composer-install has no darwin guard** (`run_onchange_after_composer-install.sh.tmpl`): `cd ~/.composer` fails on Linux if composer is installed there.
- [ ] **Cleanup depends on `old-stuff/`** (`run_onchange_after_cleanup.sh.tmpl:4`, also `macos/shells.sh:3`): hardcoded path; inline `e_arrow`/`e_success` instead.
- [ ] **Cleanup `rm -I` doesn't prompt for a single file** (`run_onchange_after_cleanup.sh.tmpl:67`), contrary to README. Use `rm -ri` or an explicit prompt.
- [ ] **run_after link scripts skipped on first apply of a fresh Mac**: their `stat` checks run at render time, before `brew bundle`. Needs a second apply; document or move checks into shell.
- [ ] **docker-login hides failures** (`run_after_docker-login.sh.tmpl`): no `/opt/homebrew/bin` on PATH; `>/dev/null 2>&1 || true` hides why it failed and it retries `op read` every apply. Add PATH, print a warning on failure.
- [ ] **Composer token visible in `ps`** (`dot_composer/modify_private_auth.json.tmpl:8`): pass via env and use `env.TOKEN` in jq.
- [ ] **`topgrade.toml` not ignored on Linux**: its `[commands]` run `macos/updates/*.sh`. Add `.config/topgrade.toml` to the non-darwin ignore list.
- [ ] **asciinema install-id deployed 0644**: add `private_` if wanted.
- [ ] **Dropshare `IdentityFile` without `IdentitiesOnly yes`** (`private_dot_ssh/config.tmpl:46-49`): may hit "Too many authentication failures" with many agent keys.
- [ ] **`WarnWeakCrypto`** breaks older OpenSSH; `IgnoreUnknown WarnWeakCrypto` guards against it.
- [ ] **Git config**:
  - `core.precomposeunicode = false` (line 87) contradicts its comment; set `true` or drop.
  - SSH signing without `gpg.ssh.allowedSignersFile` (lines 58-65): `verify-commit` fails.
  - `pl` (line 195) hardcodes `master` for submodules.
  - `help.autocorrect = 1` (line 148) runs guesses after 0.1s; consider `prompt`.
- [ ] **IDE wrappers pass relative paths** (`executable_{idea,phpstorm,datagrip}.tmpl:4`): apps launched by `open` start in `/`; make args absolute.
- [ ] **`sleepnas`** (`executable_sleepnas.tmpl:4`): `ssh nas "sudo halt &"` can fail silently; use `ssh -t nas sudo poweroff`.
- [ ] **`php-switch`** (`executable_php-switch.tmpl:8-10`): no argument writes an empty `~/.php_version`.
- [ ] **`printf` with user text as format** (`conf.d/helpers.fish:6`, `old-stuff/scripts/utils/utils.sh`): use `printf '➜ %s\n'`.
- [ ] **`gist.fish`** wraps `gist`, which isn't installed or in the Brewfile.
- [ ] **`grc.fish:6`**: `head`/`tail` have no grc config, so only overhead; stale comment at line 3.
- [ ] **1Password `plugins.sh`** (`config.fish:16-17`) would override `functions/aws.fish` if an aws plugin were ever added.
- [ ] **Startup caching**: starship init (~30ms) and dircolors (~7ms) run every start; could cache.
- [ ] **`dot_nanorc.tmpl`**: `minibar` needs nano 5.5+; check against the server's nano.
- [ ] **`fish_plugins.tmpl`**: fisher rewrites it, expect drift.
- [ ] **README gaps**: no mention of the `adminUser` prompt, `macos/shells.sh`, `macos/key.sh`, `macos/updates/`; "as follow" -> "as follows".
