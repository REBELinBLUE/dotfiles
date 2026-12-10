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
module style refers to them by name, for example `style = "bg:git fg:light"`
and `[](fg:dir bg:git)`. Switch palette with the top-level key:

```toml
palette = "afterglow"   # or "pastel"
```

Both palettes define the same names:

| Name     | Used for                  | `afterglow` | `pastel`  |
|----------|---------------------------|-------------|-----------|
| `user`   | username / os             | `#773a64`   | `#9A348E` |
| `dir`    | directory                 | `#813132`   | `#DA627D` |
| `git`    | git branch and status     | `#ac884d`   | `#FCA17D` |
| `lang`   | language versions         | `#51738c`   | `#86BBD8` |
| `docker` | docker context            | `#5ea09b`   | `#06969A` |
| `clock`  | time                      | `#505050`   | `#33658A` |
| `light`  | segment text              | `#f5f5f5`   | `#d0d0d0` |
| `dark`   | spare dark text colour    | `#151515`   | `#151515` |
| `fg`     | terminal foreground       | `#d0d0d0`   | `#d0d0d0` |

`pastel` is the original WIP colour scheme. Its text colour matches the
terminal's default foreground, which is what the original config used.

## Previewing the palettes

`starship-preview.py` (in the repo root, so `chezmoi apply` leaves it alone)
draws every palette in a config as a mock first line of the prompt: the five
segments, then the time at the right. It reads the `[palettes.*]` tables, so
it always shows the config's current colours, including palettes added later.
The active palette is marked with `*`.

Run it in a normal iTerm tab. Claude Code's `!` prefix captures the output as
text and shows the colour codes instead of colours.

```fish
python3 ~/.local/share/chezmoi/starship-preview.py                 # reads ~/.config/starship.wip.toml
python3 ~/.local/share/chezmoi/starship-preview.py path/to/starship.toml
python3 ~/.local/share/chezmoi/starship-preview.py --bold          # bold segment text
python3 ~/.local/share/chezmoi/starship-preview.py --width 120     # line width; default is the window, capped at 100
```

The default path only has the latest palettes after `chezmoi apply`. To
preview edits before applying them, pass the source file:

```fish
python3 ~/.local/share/chezmoi/starship-preview.py ~/.local/share/chezmoi/home/private_dot_config/starship.wip.toml
```

Each palette needs `user`, `dir`, `git`, `lang`, `docker` and `clock`, plus a
`_text` colour for each (`user_text`, `dir_text`, ...), or the script stops
with a `KeyError` naming the missing colour.

## What was tried

The `afterglow` palette took several rounds:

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

If the git segment's white text is ever hard to read, darken just that
colour a little: it has the lowest contrast of the set.
