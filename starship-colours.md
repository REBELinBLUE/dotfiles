# Starship WIP prompt: matching the Afterglow terminal theme

Notes on recolouring `home/private_dot_config/starship.wip.toml` to match the
iTerm [Afterglow theme](https://github.com/YabataDesign/afterglow-itermcolors)
(a copy is in `old-stuff/prefs/Afterglow.itermcolors`).

To try the WIP prompt:

```fish
set -xg STARSHIP_CONFIG ~/.local/share/chezmoi/home/private_dot_config/starship.wip.toml
```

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

Colours are defined once as named Starship palettes, and every separator and
module style refers to them by name, for example `style = "bg:git fg:git_text"`
and `[](fg:dir bg:git)`. Switch palette with the top-level key:

```toml
palette = "afterglow75"
```

### Palettes

| Palette               | What it is                                                                 |
|-----------------------|----------------------------------------------------------------------------|
| `afterglow`           | Full-strength Afterglow colours; light text on magenta and red, dark text on yellow, blue and cyan |
| `afterglow_dark_text` | Full-strength colours, dark text on every colour segment                  |
| `afterglow55`         | Colours blended 55% toward the background, grey `#d0d0d0` text            |
| `afterglow55_white`   | As `afterglow55` with bright white text; yellow and cyan blended 45%      |
| `afterglow65`         | Colours darkened to 65% brightness, bright white text                     |
| `afterglow75`         | Colours darkened to 75% brightness, bright white text (**active**)        |

Segment backgrounds in each:

| Palette               | `user`    | `dir`     | `git`     | `lang`    | `docker`  | `clock`   |
|-----------------------|-----------|-----------|-----------|-----------|-----------|-----------|
| `afterglow`           | `#9f4e85` | `#ac4142` | `#e5b567` | `#6c99bb` | `#7dd6cf` | `#505050` |
| `afterglow_dark_text` | `#9f4e85` | `#ac4142` | `#e5b567` | `#6c99bb` | `#7dd6cf` | `#505050` |
| `afterglow55`         | `#663a58` | `#6d3333` | `#8d7248` | `#4a6376` | `#548581` | `#303030` |
| `afterglow55_white`   | `#663a58` | `#6d3333` | `#796440` | `#4a6376` | `#4a726f` | `#303030` |
| `afterglow65`         | `#673356` | `#702a2b` | `#957643` | `#46637a` | `#518b87` | `#505050` |
| `afterglow75`         | `#773a64` | `#813132` | `#ac884d` | `#51738c` | `#5ea09b` | `#505050` |

### Names each palette defines

- **Segment backgrounds:** `user` (username / os), `dir` (directory), `git`
  (git branch, status and metrics), `lang` (language versions), `docker`
  (docker and kubernetes context), `clock` (time).
- **Segment text:** `user_text`, `dir_text`, `git_text`, `lang_text`,
  `docker_text`, `clock_text`. Text colour varies between schemes, so each
  segment has its own.
- **Afterglow colours:** `ag_black`, `ag_red`,
  `ag_green`, `ag_yellow`, `ag_blue`, `ag_magenta`, `ag_cyan`, `ag_white`,
  `ag_bright_black` ... `ag_bright_white`, `ag_background`, `ag_foreground`,
  `ag_selection`. These are each palette's version of the theme: the six hues
  and their bright twins get the same treatment as that palette's segments
  (darkened or blended), while black, white, the greys, background,
  foreground and selection stay as in the theme. Use them for new sections.

The `ag_` prefix matters: palette names override Starship's built-in colour
names, so a plain `red` in a darkened palette would also darken the modules
that use `red` by default (the `❯` character, status, battery).

### Other prompt settings

- **`git_metrics`** is enabled and shows lines added and removed in the working
  tree (`+12 -3`) inside the git segment, in the git colours. It hides when
  there are no changes.
- **Spacing:** neighbouring modules are one space apart, and every pill has
  a space inside its rounded ends.
  - User: `os` has a leading space (its default format has none), so the icon
    doesn't touch the opening cap.
  - Git: `git_branch` always comes first, so only it has a leading space.
    `git_status` sits in a conditional group so it adds no stray space in a
    clean repo.
  - Language and environment: any module can come first, so each has a
    trailing space only and the main `format` adds the leading one,
    `[ ](bg:lang)` and `[ ](bg:docker)`. Each is wrapped with its segment's
    modules in a conditional group, `([ ](bg:lang)$bun…)`, so an empty segment
    collapses to touching arrows rather than a coloured gap.
  - Time: `time` always comes first, so `battery` has a trailing space only.
  - Hostname: a symbol variable such as `$ssh_symbol` doesn't count as content
    in a conditional group, so `hostname` keeps its space inside `ssh_symbol`.
- **Line continuations:** every line of the multi-line `format` string except
  the last ends with `\`. A missing backslash puts a line break into the
  prompt: when the one after the docker segment was lost, `$fill` and the time
  moved to the second line.

## Claude Code status line

Claude Code's status line runs `starship statusline claude-code`
(`statusLine` in `~/.claude/settings.json`), which renders the
`[profiles] claude-code` entry at the bottom of `starship.wip.toml`. It reads
the config from `STARSHIP_CONFIG`, so it uses the chezmoi source file
directly, without `chezmoi apply`.

It is one rounded Powerline chain:

```
 󰚩 Opus 5.5 󰧑 high   chezmoi   main +368 -106  ↑ 90k ↓ 7k  󰭻 ━━━━━━╸─── 68%  󱎫 1m0s   $2.00 
```

| Segment                         | Source                                   | Colour                       |
|---------------------------------|------------------------------------------|------------------------------|
| Model 󰚩 and effort 󰧑            | `claude_model` (`$model`, `$effort`)     | `user`                       |
| Directory                       | `directory` (same settings as the prompt) | `dir`                        |
| Git branch and `+/-` lines      | `git_branch`, `git_metrics`              | `git`                        |
| Tokens in and out `↑ ↓`         | `claude_context` (`$input_tokens`, `$output_tokens`) | `docker`         |
| Context 󰭻 gauge and percentage  | `claude_context` (`$gauge`, `$percentage`) | usage: green, yellow from 60%, red from 80% |
| Duration 󱎫                      | `claude_cost` (`$duration`)              | `clock`                      |
| Cost  (money bill wave)        | `claude_cost` (`$cost`)                  | usage: green, yellow from $1, red from $5 |

The usage colours are the active palette's `ag_green`, `ag_yellow` and
`ag_red`, with `ag_bright_white` text.

How it is put together, and why:

- **Every arrow is always drawn.** Outside a git repository the git segment is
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
  `$lines_removed` (from `claude_cost`) can't go in the git segment; the git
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

## Previewing the palettes

`starship-preview.py` (in the repo root, so `chezmoi apply` leaves it alone)
shows every palette in a config side by side. For each `[palettes.*]` table it
runs `starship prompt` with that palette made active, so the glyphs, spacing,
styles and colours are exactly what the prompt draws. The active palette is
marked with `*`.

Because it is the real prompt, only the segments that apply in the directory
it runs from appear: a language segment needs a project in that language, and
git needs a repository. Use `--dir` to render from somewhere else, or
`--sample` to render from a throwaway demo project where everything shows: git
with uncommitted changes and an untracked file, Node with a `package.json`
`engines` range the running Node doesn't meet (the bold `! <1` marker),
Terraform and Terragrunt. `--sample` also shows the battery, which otherwise
only appears below its threshold, by raising the threshold to 100% in the
temporary config copy.

Run it in a normal iTerm tab. Claude Code's `!` prefix captures the output as
text and shows the colour codes instead of colours.

```fish
python3 ~/.local/share/chezmoi/starship-preview.py                  # reads the chezmoi source of starship.wip.toml
python3 ~/.local/share/chezmoi/starship-preview.py path/to/starship.toml
python3 ~/.local/share/chezmoi/starship-preview.py --dir ~/some/project  # render from this directory
python3 ~/.local/share/chezmoi/starship-preview.py --sample         # from a demo project, every segment showing
python3 ~/.local/share/chezmoi/starship-preview.py --full           # every line, not just the first
python3 ~/.local/share/chezmoi/starship-preview.py --width 120      # line width, label included; default is the window
```

### Claude Code status line

`--claude` renders the Claude Code status line (`starship statusline
claude-code`) instead of the prompt. The script feeds it sample session data
at eight context and cost levels (12% to 92% context, $0.20 to $12.85), so
each row shows a different combination of the usage colours: context turns
yellow from 60% and red from 80%, cost yellow from $1 and red from $5. Each
row is labelled with its scenario. The directory and git segments come from
the directory it runs in (`--dir`, or the demo project with `--sample`), as in
the real status line.

```fish
python3 ~/.local/share/chezmoi/starship-preview.py --claude                        # active palette
python3 ~/.local/share/chezmoi/starship-preview.py --claude --palette afterglow65  # one palette
python3 ~/.local/share/chezmoi/starship-preview.py --claude --all                  # every palette
```

The default is the chezmoi source,
`~/.local/share/chezmoi/home/private_dot_config/starship.wip.toml`, so it shows
edits before `chezmoi apply`. Pass a path to preview another file, such as the
applied `~/.config/starship.wip.toml`; with `--claude` the script stops if that
file has no `claude-code` profile.

Each line starts with the palette name, so the prompt gets the width minus
the label: the time sits a little further left than in the real prompt.

If a palette is missing a colour that a style uses, Starship drops that whole
style without a warning, so the part is drawn with no colours at all, even the
ones that do exist. The real prompt does the same.

## What was tried

The `afterglow75` palette (first called `afterglow`) took several rounds:

1. **Full-strength Afterglow colours, dark text on yellow, blue and cyan.**
   Too bold: every segment was a high-contrast block.
2. **Colours blended 55% toward the background `#212121`, grey `#d0d0d0` text.**
   The text looked washed out. Git and docker were the worst, at 2.9:1 and
   2.7:1 contrast.
3. **Same blend, bright white text, git and docker blended to 45%.**
   Contrast was fine (at least 4.9:1) but the colours still looked washed
   out. Blending toward a grey background removes saturation as well as
   brightness.
4. **Afterglow colours darkened to 75% brightness (multiplied toward black),
   bright white text.** Picked from a side-by-side preview. Darkening toward
   black keeps the saturation, so the segments stay vivid without being as
   loud as the full colours.
5. **Time segment** started on the selection grey `#303030`, which was too
   faint, so it moved to Afterglow's bright black `#505050`.

White text has the lowest contrast on the docker (2.8:1) and git (3.0:1)
segments. Darkening those two to 65% and making segment text bold was tried
and undone.
