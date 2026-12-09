# Starship WIP prompt: matching the Afterglow terminal theme

Notes on recolouring `home/private_dot_config/starship.wip.toml` to match the
iTerm [Afterglow theme](https://github.com/YabataDesign/afterglow-itermcolors)
(a copy is in `old-stuff/prefs/Afterglow.itermcolors`).

To try the WIP prompt:

```fish
set -xg STARSHIP_CONFIG ~/.config/starship.wip.toml
```

## Afterglow palette

| Role         | Colour    |
|--------------|-----------|
| black        | `#151515` |
| red          | `#ac4142` |
| green        | `#7e8e50` |
| yellow       | `#e5b567` |
| blue         | `#6c99bb` |
| magenta      | `#9f4e85` |
| cyan         | `#7dd6cf` |
| white        | `#d0d0d0` |
| bright black | `#505050` |
| bright white | `#f5f5f5` |
| background   | `#212121` |
| foreground   | `#d0d0d0` |
| selection    | `#303030` |

The bright colours 9 to 14 are the same as 1 to 6. Ghostty's built-in
`Afterglow` theme has identical values.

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
