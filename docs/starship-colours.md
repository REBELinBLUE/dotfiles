# Starship prompt: matching the Afterglow terminal theme

Notes on recolouring `home/private_dot_config/starship.toml` to match the
iTerm [Afterglow theme](https://github.com/YabataDesign/afterglow-itermcolors). chezmoi installs it as
`~/.config/starship.toml`, Starship's default config, so edits show after
`chezmoi apply`.

## Afterglow palette

All 23 colours in `Afterglow.itermcolors`:

| ANSI | Role           | Colour    |
|------|----------------|-----------|
| 0    | black          | `#151515` |
| 1    | red            | `#ac4142` |
| 2    | green          | `#7e8e50` |
| 3    | yellow         | `#e5b567` |
| 4    | blue           | `#6c99bb` |
| 5    | magenta        | `#9f4e85` |
| 6    | cyan           | `#7dd6cf` |
| 7    | white          | `#d0d0d0` |
| 8    | bright black   | `#505050` |
| 9    | bright red     | `#ac4142` |
| 10   | bright green   | `#7e8e50` |
| 11   | bright yellow  | `#e5b567` |
| 12   | bright blue    | `#6c99bb` |
| 13   | bright magenta | `#9f4e85` |
| 14   | bright cyan    | `#7dd6cf` |
| 15   | bright white   | `#f5f5f5` |
|      | background     | `#212121` |
|      | foreground     | `#d0d0d0` |
|      | bold           | `#d0d0d0` |
|      | cursor         | `#d0d0d0` |
|      | cursor text    | `#151515` |
|      | selection      | `#303030` |
|      | selected text  | `#d0d0d0` |

The bright colours 9 to 14 are the same as 1 to 6.

## How the config is set up

Colours are defined once, in a Starship palette called `afterglow`, and every
separator and module style refers to them by name, for example
`style = "bg:vcs fg:vcs_text"` and `[](fg:dir bg:vcs)`. The top-level key
makes it active:

```toml
palette = "afterglow"
```

### The colours are darkened

The palette is not the theme's colours as they are. The six hues (red, green,
yellow, blue, magenta, cyan, and their bright twins, which are the same) are
darkened to 75% brightness: each RGB channel is multiplied by 0.75, toward
black. Darkening toward black keeps the saturation, so the segments stay vivid
without being as loud as the full-strength colours, and bright white text
reads well on every segment. Black, white, the greys, background, foreground
and selection are left as in the theme.

| Segment   | Afterglow colour      | Theme     | Darkened (in the palette) |
|-----------|-----------------------|-----------|---------------------------|
| `user`    | magenta               | `#9f4e85` | `#773a64`                 |
| `dir`     | red                   | `#ac4142` | `#813132`                 |
| `vcs`     | yellow                | `#e5b567` | `#ac884d`                 |
| `tooling` | blue                  | `#6c99bb` | `#51738c`                 |
| `context` | cyan                  | `#7dd6cf` | `#5ea09b`                 |
| `sysinfo` | bright black (grey)   | `#505050` | `#505050` (not darkened)  |

Segment text is bright white `#f5f5f5` on every segment.

### Names the palette defines

- **Segment backgrounds:** `user` (username / os), `dir` (directory), `vcs`
  (git branch, status, metrics and package version), `tooling` (language
  and tool versions), `context` (AWS, container, docker and kubernetes
  context), `sysinfo` (battery and time).
- **Segment text:** `user_text`, `dir_text`, `vcs_text`, `tooling_text`,
  `context_text`, `sysinfo_text`. All bright white at the moment, but kept
  separate so a segment can change on its own.
- **Afterglow colours:** `ag_black`, `ag_red`, `ag_green`, `ag_yellow`,
  `ag_blue`, `ag_magenta`, `ag_cyan`, `ag_white`, `ag_bright_black` ...
  `ag_bright_white`, `ag_background`, `ag_foreground`, `ag_selection`. The
  whole theme, with the hues darkened as above. Use them for new sections.

The `ag_` prefix matters: palette names override Starship's built-in colour
names, so a plain `red` in the palette would also darken the modules that use
`red` by default (the `❯` character, status, battery).

### Other prompt settings

- **`git_metrics`** is enabled and shows lines added and removed in the working
  tree (`+12 -3`) inside the vcs segment, in the vcs colours. It hides when
  there are no changes.
- **Read-only directories** get a lock `󰌾` (`nf-md-lock`) after the path, in
  the directory colours, in both `format` and `repo_root_format`. It sits in a
  conditional group, so it adds nothing in a writable directory.
- **Spacing:** neighbouring modules are one space apart, and every pill has
  a space inside its rounded ends.
  - User: `os` has a space either side (its default format has none), so the
    icon doesn't touch the opening cap. `shell` (the running shell as an icon,
    e.g. 󰈺 for fish) and `username` have a trailing space only. `shell` is
    currently disabled.
  - VCS: `git_branch` always comes first, so only it has a leading space.
    `git_status` sits in a conditional group so it adds no stray space in a
    clean repo.
  - Tooling and context: any module can come first, so each has a
    trailing space only and the main `format` adds the leading one,
    `[ ](bg:tooling)` and `[ ](bg:context)`. Each is wrapped with its
    segment's modules in a conditional group, `([ ](bg:tooling)$buf…)`, so an
    empty segment collapses to touching arrows rather than a coloured gap.
  - Sysinfo: `$fill` (or the pill's opening space) always comes first, so
    `battery` and `time` both have a trailing space only. `battery` comes
    after `time`, at the right edge.
  - Hostname: a symbol variable such as `$ssh_symbol` doesn't count as content
    in a conditional group, so `hostname` keeps its space inside `ssh_symbol`.
- **VCS segment:** `git_branch` adds `:$remote_branch` when the upstream
  branch has a different name. `git_commit` (the hash on a detached HEAD) and
  `git_state` (`(REBASING 1/2)` and so on) have the vcs colours set: their
  default styles have no background, so they broke out of the segment. The
  `git_status` symbols (`!` modified, `?` untracked, `⇡` ahead and so on) and
  the `git_state` labels are written out in the config with comments, as a
  reference; they're Starship's defaults. The segment ends with `package`,
  the project version from package.json, Cargo.toml and similar, as it
  describes the project rather than a tool.
- **Tooling segment:** the language and tool modules (`conda`, `helm`, `mise`,
  `opa`, `terraform` and so on) in alphabetical order, then
  `custom.terragrunt` (disabled). Version-based modules use
  `([$symbol $version ]($style))`: the symbol doesn't count as content in a
  conditional group, so a module hides when it can't get a version because
  the tool isn't installed. Before, Gradle's `.kts` build files showed a bare
  Kotlin icon. `python` also shows when only a virtualenv is active
  (`([$symbol( $version) (\($virtualenv\) )]($style))`). `terraform` (its
  workspace), `conda` and `mise` show other values, so they keep their plain
  formats.
- **Context segment:** `aws` (profile, region and, with temporary
  credentials such as an `aws-vault exec` session, the time left, e.g.
  `[44m59s]`), `container` (the container the shell runs in, Linux only),
  `docker_context` and `kubernetes`, in the context colours. `aws` only shows
  when a profile, credentials or an aws-vault session is active.
- **Second line:** `jobs`, `shlvl`, `sudo`, `cmd_duration`, `status`, then
  the prompt character, so the exit code sits right before `❯`. `shlvl` shows
  the nested shell depth from 2 levels deep, but is disabled because VS Code
  terminals report 3. `sudo` would show while sudo credentials are cached, but
  is disabled. `cmd_duration` shows when the last command took 2s or longer;
  it has no `symbol` option, so its icon is written into its `format`. Every
  module on this line has a trailing space only, so neighbours are one space
  apart and the line starts in the first column.
- **Right prompt:** `right_format = "$direnv"`, at the right of the input
  line: direnv's icon while an `.envrc` is loaded, or a message when it's
  denied or not allowed. The messages end in a space, which leaves a gap at
  the right edge. Earlier tries: `status` and `cmd_duration` (they describe
  the last command, so they sit better next to the prompt character) and a
  reverse powerline pill repeating `aws` and `kubernetes`.
- **Transient prompt:** `config.fish` defines `starship_transient_prompt_func`
  and calls `enable_transience`, so once a command runs its prompt collapses
  to the prompt character (still green or red by exit code). Scrollback stays
  clean, and selecting text no longer picks up the segment arrows. A right
  side showing the time each command ran (`starship_transient_rprompt_func`
  and the `transient_right` profile, a sysinfo pill around `$time`) is
  commented out in both files.
  In VS Code's terminal, `config.fish` binds Enter to Starship's
  `__starship_transient_execute` instead of calling `enable_transience`.
  Since fish 4.1, transience works by fish calling `fish_prompt
  --final-rendering`, but VS Code's shell integration wraps `fish_prompt`
  without passing its arguments on, so Starship never saw the flag. The Enter
  binding sets `$TRANSIENT`, which Starship's prompt reads directly.
- **Line continuations:** every line of the multi-line `format` string except
  the last ends with `\`. A missing backslash puts a line break into the
  prompt: when the one after the context segment was lost, `$fill` and the time
  moved to the second line.

## Checking for new options

`docs/starship-options.py` compares `starship.toml` with the schema published
for a Starship release. It lists the modules and options not used here, and
any config keys the release no longer knows.

```fish
python3 ~/.local/share/chezmoi/docs/starship-options.py                   # the installed version
python3 ~/.local/share/chezmoi/docs/starship-options.py --release latest  # the newest release
python3 ~/.local/share/chezmoi/docs/starship-options.py --since 1.27.0    # only what was added after 1.27.0
python3 ~/.local/share/chezmoi/docs/starship-options.py --update          # accept the list as the new baseline
```

Each run ends with what changed since the baseline, `starship-options.json`.
Only `--update` rewrites that file: run it once you've dealt with the changes,
and commit the result.

## Modules not used yet

The Starship modules the main prompt doesn't use (as of starship 1.28):

- **Cloud and infrastructure** (would go in the context segment):
  `gcloud`, `azure`, `openstack`, `scaleway`, `pulumi`, `vagrant`, `nats`.
- **Environments and package managers:** `pixi`, `spack`, `nix_shell`,
  `guix_shell`, `singularity`, `netns`.
- **Shell and system:** `memory_usage`, `localip`.
- **Other version control:** `fossil_branch`, `fossil_metrics`, `hg_branch`,
  `hg_state`, `jj_bookmark`, `jj_change`, `jj_metrics`, `jj_status`,
  `pijul_channel`, `vcs`, `vcsh`.

`shell` and `sudo` are configured but disabled.

`claude_model`, `claude_context` and `claude_cost` only work in the Claude Code
status line, where they are used.

The tooling modules, and `package`, `aws`, `container`, `shlvl` and `sudo`, use
the icons from the Nerd Font symbols preset (`starship preset
nerd-font-symbols`). The preset has none for `daml`, `quarto` or `mise`, so
they use `nf-md-lambda` (after Daml's default `Λ`), `nf-md-chart_pie` (like
Quarto's quartered logo) and `nf-md-chef_hat` (mise en place).

## Options worth trying

Starship options not set yet that look useful, most useful first:

- **`aws.expiration_symbol` and `$duration`:** time left on an `aws-vault`
  session, for example
  `format = '[$symbol $profile( \($region\))( $duration) ]($style)'`. The
  expiration symbol shows once it runs out.
- **`kubernetes.contexts`:** per-context styles and aliases, such as a red
  background for any context matching `prod`. At the moment `sandbox` looks
  the same as production would.
- **`kubernetes.detect_files` / `detect_folders`:** show the kubernetes
  context only in kube projects (`k8s/`, `helmfile.yaml`) rather than
  everywhere.
- **`cmd_duration.show_notifications` and `min_time_to_notify`:** a macOS
  notification when a long command (`terraform apply`, a build) finishes.
- **`continuation_prompt`:** what shows on the second line of a multi-line
  command (default `[∙](bright-black) `).
- **`status.pipestatus = true`:** the exit code of each command in a pipeline,
  for example `[0|1|0]`.
- **`git_commit.tag_disabled = false`:** shows the tag when on a tagged
  commit. The preset tag icon is there, but tags are off by default.
- **`git_status` symbols:** for example `ahead = "⇡${count}"`,
  `behind = "⇣${count}"`, `stashed = "≡"`, to show counts and stashes.
- **`git_branch.truncation_length`:** shortens long branch names such as
  `feat/DEVOPS-3128-some-long-description`.
- **`time.time_range`:** shows the clock only during set hours.
- **`env_var` module:** shows any environment variable as its own module, for
  example `AWS_VAULT` or `TF_WORKSPACE`.
- **`starship timings`:** a command, not an option. It lists how long each
  module took for the current prompt, for when the prompt feels slow.

`starship explain` only covers the main prompt. It has no option for a
profile, and pointing it at the status line format leaves the Claude modules
empty because it doesn't read the session data. Use
`starship-preview.py --claude` to check the status line instead.

## Suggested improvements

Not done yet:

- **Trim the copied docs.** The `status` options table, the commented-out
  `os.symbols` list and the `character` options are about 100 lines copied
  from starship.rs.
- **Palette colours on the second line.** `direnv` (`bold bright-yellow`),
  `jobs` (`blue`), `sudo` (`purple`) and `status` (`red`) use plain colour
  names, which come from the full-strength iTerm colours. `ag_yellow`,
  `ag_blue`, `ag_magenta` and `ag_red` would match the rest of the prompt.
  `character` can stay as it is so `❯` stays bright.
- **Terraform's `default` workspace.** It always shows. Starship can't hide
  one value, so either drop `$workspace` from the format or keep it.
- **`custom.terragrunt`.** Disabled, and `detect_extensions = ["tfvars"]` is
  marked as unsure. Starship only checks the current directory, which is why
  it missed `…/clusters/deploy/prod`. A `when` command could look for
  `root.hcl` in parent directories instead. Otherwise remove it.
- **`command_timeout = 5000`.** A hanging command (`terragrunt --version`,
  `mise`) can stall the prompt for up to 5 seconds. The default is 500ms;
  1000 is a safer middle ground.
- **mise shows `unhealthy`** wherever there's a `mise.toml` and mise isn't
  set up. Disable it again if mise isn't used.
- **Kubernetes shows `sandbox` everywhere.** Per-context styles or
  `detect_files` (see the options above) would make it more useful.
- **Separate sysinfo pill.** `$fill` sits inside the sysinfo segment, so the
  grey bar runs from the context segment to the right edge. Closing the
  context segment, using a plain `$fill` and putting `battery` and `time` in
  their own rounded pill would leave a gap in the middle, as in most
  two-sided prompts.

- **Values the formats leave out.** Compared with Starship's default formats,
  these modules drop a variable, which only matters for languages in use:
  `dotnet` `$tfm` (target framework, e.g. `net8.0`), `elixir` `$otp_version`,
  `ocaml` `$switch_indicator$switch_name` (the opam switch), `c`, `cpp` and
  `fortran` `$name` (the compiler, e.g. `clang`) and `raku` `$vm_version`.
  `meson` has no version at all, so it shows `$project`, and only inside
  `meson devenv`.

Timings (`starship timings`) in this repo: `git_status` and `git_metrics`
about 30ms each, `python` about 23ms (it shows here because of
`starship-preview.py`). No module is slow.

## Claude Code status line

Claude Code's status line runs `starship statusline claude-code`
(`statusLine` in `~/.claude/settings.json`), which renders the
`[profiles] claude-code` entry at the bottom of `starship.toml`. It reads the
installed `~/.config/starship.toml`, so changes show after `chezmoi apply`.

It is one rounded Powerline chain:

```
 󰚩 Opus 5.5 󰧑 high   chezmoi   main +368 -106  ↑ 90k ↓ 7k  󰭻 ━━━━━━╸··· 68%  󱎫 1m0s   $2.00 
```

| Segment                         | Source                                   | Colour                       |
|---------------------------------|------------------------------------------|------------------------------|
| Model 󰚩 and effort 󰧑            | `claude_model` (`$model`, `$effort`)     | `user`                       |
| Directory                       | `directory` (same settings as the prompt) | `dir`                        |
| Git branch and `+/-` lines      | `git_branch`, `git_metrics`              | `vcs`                        |
| Tokens in and out `↑ ↓`         | `claude_context` (`$input_tokens`, `$output_tokens`) | `context`        |
| Context 󰭻 gauge and percentage  | `claude_context` (`$gauge`, `$percentage`) | usage: green, yellow from 60%, red from 80% |
| Duration 󱎫                      | `claude_cost` (`$duration`)              | `sysinfo`                    |
| Cost  (money bill wave)        | `claude_cost` (`$cost`)                  | usage: green, yellow from $1, red from $5 |

The usage colours are the palette's `ag_green`, `ag_yellow` and
`ag_red`, with `ag_bright_white` text.

How it is put together, and why:

- **Every arrow is always drawn.** Outside a git repository the vcs segment is
  empty but stays in the chain, as in a Powerline prompt.
- **Usage colours and arrows.** An arrow needs the colours on both sides. The
  arrows next to context and cost take the usage colour from `prev_bg`, the
  previous part's background. `prev_bg` only works inside one module's format,
  so those modules draw their own joins, and an empty `[]($style)` at the
  start lets the first join pick it up.
- **Order.** Context and cost can't be adjacent: an arrow between two usage
  colours would need both from `prev_bg`. Duration sits between them, in a
  fixed colour.
- **One module, one place.** A module's output can't be split, so the effort
  level stays next to the model, and Claude's own session `$lines_added` and
  `$lines_removed` (from `claude_cost`) can't go in the vcs segment; the vcs
  segment uses `git_metrics` (uncommitted changes) instead.
- **Effort** is hidden when Claude Code doesn't send one (models without the
  effort setting).
- **Directory** is the folder the status line runs in, which is Claude Code's
  working folder, not the `cwd` in the session data.
- **Gauge** uses thin lines (`━`, `╸`) and a faint middle dot `·` for the
  empty part: block characters fill the cell and look like a solid slab on a
  coloured background. The dot is wrapped in the terminal escapes for faint
  text (`\u001b[2m` … `\u001b[22m`) because the gauge has no separate style
  for its empty part.

Other variables the Claude modules offer, not used yet: `claude_model`
`$model_id` and `model_aliases` (to shorten names); `claude_context`
`$curr_input_tokens`, `$curr_output_tokens`, `$curr_cache_read_tokens`,
`$curr_cache_creation_tokens`, `$total_tokens` (window size); `claude_cost`
`$api_duration`, `$lines_added`, `$lines_removed`. See
<https://starship.rs/advanced-config/#statusline-for-claude-code>.

## Previewing the prompt

`starship-preview.py` (in the repo root, so `chezmoi apply` leaves it alone)
renders the prompt with the real `starship prompt`, so the glyphs, spacing,
styles and colours are exactly what the prompt draws, in the config's
palette.

It has two modes:

- **Live (the default):** the prompt as it draws in the current directory,
  or `--dir`, with your real environment. Only the segments that apply there
  appear: a tooling module needs a project in that language or tool, and the
  vcs segment needs a repository. `--full` shows both lines. The right
  prompt is drawn at the right edge of the input line, as the shell would,
  in both modes.
- **Samples (`--sample`):** one labelled prompt per made-up state, both lines
  each, like the `--claude` rows. The states: a git repo with changes
  (package version, Node with an unmet `engines` range showing `! <1`,
  Terraform and Terragrunt), a branch whose upstream has another name
  (`feature:main`), a detached HEAD (`HEAD (0a3bc24)`), a rebase stopped part
  way (`(REBASING 1/2)`), a failed 5s command, Ctrl-C with two background
  jobs, a read-only directory (the lock), a deep path (truncated), a Python
  virtualenv, a Gradle/Java project, an `.envrc` direnv hasn't allowed (on
  the right), an aws-vault session with its time left (`[44m59s]`), meson
  devenv (`󰔷 demo`), SSH (the hostname shows) and the battery. The demo
  directories sit in a stand-in home directory, so they show as `~/plain` and
  so on, and the real virtualenv, AWS, SSH and direnv variables are removed
  so they don't leak into every row. Your real kube and AWS config are still
  used, so the kubernetes context shows. The battery row uses a copy of the
  config with the threshold raised to 100%.

Run it in a normal iTerm tab. Claude Code's `!` prefix captures the output as
text and shows the colour codes instead of colours.

```fish
python3 ~/.local/share/chezmoi/starship-preview.py                  # live, reads the chezmoi source of starship.toml
python3 ~/.local/share/chezmoi/starship-preview.py path/to/starship.toml
python3 ~/.local/share/chezmoi/starship-preview.py --dir ~/some/project  # live, from this directory
python3 ~/.local/share/chezmoi/starship-preview.py --full           # live, both lines
python3 ~/.local/share/chezmoi/starship-preview.py --sample         # labelled sample states
python3 ~/.local/share/chezmoi/starship-preview.py --width 120      # line width; default is the window
```

To add a state, add a row to `PROMPT_SAMPLES` in the script: a label, one of
the demo directories, extra environment variables and extra
`starship prompt` arguments (such as `--status=1`).

### Claude Code status line

`--claude` renders the Claude Code status line (`starship statusline
claude-code`) instead of the prompt. The script feeds it sample session data
at eight context and cost levels (12% to 92% context, $0.20 to $12.85), so
each row shows a different combination of the usage colours: context turns
yellow from 60% and red from 80%, cost yellow from $1 and red from $5. Each
row is labelled with its scenario. The directory and vcs segments come from
the directory it runs in (`--dir`, or the demo project with `--sample`), as in
the real status line.

```fish
python3 ~/.local/share/chezmoi/starship-preview.py --claude
python3 ~/.local/share/chezmoi/starship-preview.py --claude --sample  # from the demo project
```

The default is the chezmoi source,
`~/.local/share/chezmoi/home/private_dot_config/starship.toml`, so it shows
edits before `chezmoi apply`. Pass a path to preview another file, such as the
applied `~/.config/starship.toml`; with `--claude` the script stops if that
file has no `claude-code` profile.

In `--claude` mode each row starts with its scenario label, so the status
line gets the width minus the label.

If the palette is missing a colour that a style uses, Starship drops that whole
style without a warning, so the part is drawn with no colours at all, even the
ones that do exist. The real prompt does the same.

## What was tried

The `afterglow` palette took several rounds. Each was its own palette in the
config for a while (`afterglow`, `afterglow_dark_text`, `afterglow55`,
`afterglow55_white`, `afterglow65`, `afterglow75`); only the darkened 75% one
was kept, and renamed `afterglow`.

1. **Full-strength Afterglow colours, dark text on yellow, blue and cyan.**
   Too bold: every segment was a high-contrast block.
2. **Colours blended 55% toward the background `#212121`, grey `#d0d0d0` text.**
   The text looked washed out. VCS and context were the worst, at 2.9:1 and
   2.7:1 contrast.
3. **Same blend, bright white text, vcs and context blended to 45%.**
   Contrast was fine (at least 4.9:1) but the colours still looked washed
   out. Blending toward a grey background removes saturation as well as
   brightness.
4. **Afterglow colours darkened to 75% brightness (multiplied toward black),
   bright white text.** Picked from a side-by-side preview. Darkening toward
   black keeps the saturation, so the segments stay vivid without being as
   loud as the full colours.
5. **Time segment** started on the selection grey `#303030`, which was too
   faint, so it moved to Afterglow's bright black `#505050`.

White text has the lowest contrast on the context (2.8:1) and vcs (3.0:1)
segments. Darkening those two to 65% and making segment text bold was tried
and undone.
