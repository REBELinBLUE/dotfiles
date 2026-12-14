# Repo review: open items

Review done 2026-12-09 by Opus 5.5, re-checked against the code 2026-12-14

No secrets found in tracked files or git history.

## High

- [ ] **`macos/key.sh` wipes the YubiKey with no prompt, and is broken**
  Executable, and first real action is `ykman openpgp reset -f` (line 10). `KEYID` never set (line 53 commented) so `gpg --edit-key $KEYID` runs empty. `no-greating` typo (line 36) makes gpg error. `unset $GNUPGHOME` (line 133) should be `unset GNUPGHOME`. `sudo cp -avi $GNUPGHOME ~/Scratch` (line 95) misses the `.asc` exports written to cwd, so line 136 finds nothing.
  Fix: `chmod -x`, add a confirmation or `exit 1` guard before the reset, fix typo/unset/KEYID.

- [ ] **Two GnuPG installs; wakeup restarts the wrong one** (`home/executable_dot_wakeup.tmpl:3-5`, `home/private_dot_gnupg/private_gpg-agent.conf:3`, `run_onchange_after_99-gpgconf-restart.sh.tmpl`)
  `gpg` on PATH is Homebrew 2.5, but wakeup and `pinentry-program` use MacGPG2 2.2. Wakeup also uses `pkill -9 gpg-agent` rather than `gpgconf --kill`. Neither GPG Suite nor `pinentry-mac` is in the Brewfiles (only curses `pinentry`, `all.Brewfile:314`), so a fresh Mac has no working PIN entry.
  Fix: pick one. For brew: add `pinentry-mac`, set `pinentry-program /opt/homebrew/bin/pinentry-mac`, wakeup uses `/opt/homebrew/bin/gpgconf --kill gpg-agent` then `--launch gpg-agent`, update the gpg onchange script path, and drop `/usr/local/MacGPG2/bin` from `PATH` in `conf.d/01-macos.fish:48-49`.

## Medium

- [ ] **`cp`/`mv`/`rm` wrappers run in non-interactive fish** (`home/private_dot_config/fish/functions/{cp,mv,rm}.fish`)
  `fish -c 'cp a b' </dev/null` prompts, returns 1 and skips the overwrite, so scripts and tools using the login shell silently fail.
  Fix: `if status is-interactive; command cp -iv $argv; else; command cp $argv; end`.

- [ ] **`ls` wrapper mangles names in pipes** (`functions/ls.fish:8`, same in `dir.fish:8`)
  GNU ls `-F` classifies even when not a tty, so `for f in (ls)` / `ls | xargs` get `name*` and `dir/`. `-G` is `--no-group` in GNU ls, not colour.
  Fix: `--classify=auto` instead of `-F`, drop `-G` and the redundant `path "."` default.

- [ ] **marks.fish issues** (`conf.d/marks.fish`)
  - `sed -i=''` (lines 52, 102) becomes `-i=` and GNU sed writes a `~/.sdirs=` backup. Use `sed -i` or rewrite with `string match -v`.
  - About 50ms of 110ms startup: `_update_completions` (line 185) spawns ~10 processes; `touch` (line 31) every start.
  - Completions only ever added, so deleted bookmarks still complete.
  - `_valid_bookmark` (line 163) `[ $bookmark=$argv[1] ]` is always true; `cut -f2 -d _` truncates `my_proj`.
  - `list_bookmarks` awk `/DIR_.+/` matches any env line containing `DIR_`.
  Fix: parse in-process, e.g. `set -l marks (string match -rg '^export DIR_(\w+)=' < $SDIRS)`, `complete -e -c g; complete -c g -fa "$marks"`, `test -e $SDIRS; or touch $SDIRS`.

- [ ] **Git aliases that can delete work** (`home/private_dot_config/private_git/config`)
  - `wash` (line 233): `git branch | grep -v '^*'` keeps `+ ` lines (branches in other worktrees), then `git branch -D +` errors; also force-deletes every unmerged branch. Use `git for-each-ref --format='%(refname:short)' refs/heads | grep -vxE 'main|master' | xargs git branch -d`.
  - `done` (line 236): force-deletes `@{-1}` even when already on main. Capture current branch, refuse on main/master, use `-d`.

- [ ] **`worktree` script** (`home/private_dot_local/private_bin/executable_worktree.tmpl`)
  - `remove` with a path relative to the repo root skips `sync_back_includes` (line 562), so changed `.envrc` etc. are lost. Resolve the path from `git worktree list --porcelain` first.
  - `move -f x y` takes `-f` as the path (`cmd_move`, lines 493-509; completion offers `-f`). Parse options like `cmd_remove` does.
  - No check for a bare `.bare` setup (`repo_root`, lines 170-180), so in a normal clone it creates worktrees inside the working tree. Require `basename "$common_dir"` = `.bare`.
  - Completion declares `--from=` style but script only accepts `--from <ref>`. Stale comment at `completions/worktree.fish:1`.

- [ ] **`macos/defaults.sh` stops partway on a fresh Mac** (lines 162-165, 291)
  `PlistBuddy Set` fails when the key or plist doesn't exist yet; `set -e` skips the rest. `killall Dock Finder SystemUIServer` fails if one isn't running.
  Fix: `Set ... || Add ...`, `killall ... || true`.

- [ ] **Global git ignore hides real files** (`home/private_dot_config/private_git/ignore:15-30`)
  `*.sql`, `*.jar` (incl. `gradle-wrapper.jar`), `*.zip`, `*.gz`, `*.phar`, `*.log`. Keep only OS/editor junk globally.

- [ ] **`00-defaults.fish` sets a locale the server may not have** (`conf.d/00-defaults.fish:3-5`)
  The macOS-only parts (Homebrew, `nvm_prefix`, `EDITOR`) have moved to `01-macos.fish`, which is ignored off macOS. `en_GB.UTF-8` is still set everywhere and may not be generated on the server.
  Fix: only set it if `locale -a` lists it, or move it to `01-macos.fish` / `01-server.fish`.


- [ ] **`onePasswordInstalled` is fixed at `chezmoi init` time** (`home/.chezmoi.toml.tmpl:11`)
  `lookPath "op"` runs when the config is generated and the result is stored in the chezmoi config file. On a fresh Mac `op` isn't installed at init, so it's stored as `false` and stays `false` after `01-brew-install` installs `op`: the secret files never appear until `chezmoi init` is re-run.
  Now documented in the README and noted in a comment at line 10. Proper fix: call `lookPath "op"` in the templates themselves (e.g. a `.chezmoitemplates` partial).

- [ ] **`dot_dircolors` has no modern TERM entries** (lines 30-69)
  tmux, Ghostty, kitty, alacritty, wezterm get empty `LS_COLORS`. Add `TERM *color*`, `TERM tmux*`, `TERM xterm*`, `TERM alacritty`, `TERM wezterm`, `COLORTERM ?*`.

## Low

- [ ] **brew-install swallows failures** (`run_onchange_after_01-brew-install.sh.tmpl:12`): `|| echo` means a partial failure (e.g. `mas` before App Store sign-in) is recorded as done and not retried until a Brewfile changes. Exit 1 after the message, as `06-nvm-lts-install` does. (The krewfile script has gone; krew plugins are now in `all.Brewfile`.)
- [ ] **brew-bundle hash uses raw templates** (`run_onchange_after_01-brew-install.sh.tmpl:3-6`): it hashes the four source files, so switching `machine` doesn't re-run. Hash the rendered file instead: `{{ includeTemplate "dot_brewfile.tmpl" . | sha256sum }}` (that already covers the `.chezmoitemplates` Brewfiles).
- [ ] **Cleanup depends on `old-stuff/`** (`run_onchange_before_01-cleanup.sh.tmpl:4`): hardcoded path; inline `e_arrow`/`e_warning`/`e_success` instead. (`macos/shells.sh` no longer sources it.)
- [ ] **Cleanup `rm -rI` doesn't prompt for a single file** (`run_onchange_before_01-cleanup.sh.tmpl:68`): the script's PATH gets BSD `/bin/rm`, which with `-I` only asks for a directory or more than three files, contrary to README. Use `rm -ri` or an explicit prompt.
- [ ] **run_after link scripts skipped on first apply of a fresh Mac**: their `stat` checks run at render time, before `brew bundle`. Needs a second apply; document or move checks into shell.
- [ ] **Composer token visible in `ps`** (`dot_composer/modify_private_auth.json.tmpl:9`): `--arg token` puts it on jq's command line. Export it and use `env.TOKEN` in jq.
- [ ] **Git config**:
  - SSH signing without `gpg.ssh.allowedSignersFile` (lines 58-65): `verify-commit` fails.
  - `pl` (line 195) hardcodes `master` for submodules.
- [ ] **IDE wrappers pass relative paths** (`executable_{idea,phpstorm,datagrip}.tmpl:4`): apps launched by `open` start in `/`; make args absolute.
- [ ] **`sleepnas`** (`executable_sleepnas.tmpl:4`): `ssh nas "sudo halt &"` can fail silently; use `ssh -t nas sudo poweroff`.
- [ ] **`php-switch`** (`executable_php-switch.tmpl:8-10`): no argument writes an empty `~/.php_version`.
- [ ] **`printf` with user text as format** (`conf.d/helpers.fish:5`, `old-stuff/scripts/utils/utils.sh`): use `printf '➜ %s\n'`.
- [ ] **`grc.fish:8`**: `head`/`tail` have no grc config, so only overhead; comment at line 6 ("conf.d runs before config.fish sets PATH") is stale now PATH is set in `conf.d/01-macos.fish`.
- [ ] **1Password `plugins.sh`** (`config.fish:35-36`) would override `functions/aws.fish` if an aws plugin were ever added.
- [ ] **Startup caching**: starship init (~30ms, `config.fish:17`) and dircolors (~7ms, `conf.d/00-defaults.fish:14`) run every start; could cache.
- [ ] **`dot_nanorc.tmpl`**: `minibar` needs nano 5.5+; check against the server's nano.
- [ ] **`fish_plugins.tmpl`**: fisher rewrites it, expect drift.
- [ ] **Stale references after the 12 Dec refactor**:
  - `00-exports.fish` no longer exists but is named in `config.fish:1`, `run_onchange_after_06-nvm-lts-install.sh.tmpl:27` and `executable_nvm-lts-update.tmpl:23` (now `00-defaults.fish` / `01-macos.fish`).
  - `.chezmoiignore.tmpl` still lists `.krewfile`, which is no longer managed.
  - `run_onchange_after_load-launchagents.sh.tmpl` has no number, unlike the other scripts, so its order relative to them is alphabetical (after `06`, before `99`).

## Resolved since 2026-12-09

- `SSH_AUTH_SOCK` override: fish no longer sets it; the `com.1password.SSH_AUTH_SOCK` LaunchAgent links the 1Password socket to launchd's instead, so a forwarded agent over SSH is left alone.
- macOS-only exports deployed on Linux: moved to `conf.d/01-macos.fish` (only the locale remains, see Medium).
- Git config: `core.precomposeunicode = true`, `help.autocorrect = prompt`.
- `gist.fish` removed.
- `macos/shells.sh` no longer sources `old-stuff/`.
- README gaps: `adminUser` prompt, `macos/shells.sh`, `macos/key.sh` now documented; `macos/updates/` no longer exists; "as follow" fixed.
