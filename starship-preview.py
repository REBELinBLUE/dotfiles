#!/usr/bin/env python3
"""Preview every palette in a Starship config as a mock prompt line.

Reads the [palettes.*] tables, so it always shows the config's current
colours. Run it in a real terminal (iTerm), not through Claude Code's `!`,
which shows the colour codes as text.

    python3 starship-preview.py                    # ~/.config/starship.wip.toml
    python3 starship-preview.py path/to/starship.toml
    python3 starship-preview.py --bold             # bold segment text
    python3 starship-preview.py --width 100        # line width (default: window)
"""

import argparse
import os
import shutil
import tomllib

# The prompt's segments, with sample text, in the order the config draws them
SEGMENTS = [
    ("user", "stephen.ball "),
    ("dir", " …/chezmoi "),
    ("git", "  main ! "),
    ("lang", "  v22.1 "),
    ("docker", "  default "),
]
CLOCK = " 14:01:26 "

LEFT_CAP = ""     # rounded start of the first line
ARROW = ""        # between segments and after the last one
CLOCK_START = ""  # before the time
CLOCK_END = ""    # rounded end of the time

RESET = "\x1b[0m"


def rgb(value):
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def fg(value):
    return "\x1b[38;2;%d;%d;%dm" % rgb(value)


def bg(value):
    return "\x1b[48;2;%d;%d;%dm" % rgb(value)


def line(palette, width, bold):
    """Return the mock prompt line and its visible width."""
    on, off = ("\x1b[1m", "\x1b[22m") if bold else ("", "")
    out = fg(palette["user"]) + LEFT_CAP
    visible = 1
    for i, (name, text) in enumerate(SEGMENTS):
        out += bg(palette[name]) + fg(palette[f"{name}_text"]) + on + text + off
        visible += len(text)
        after = bg(palette[SEGMENTS[i + 1][0]]) if i + 1 < len(SEGMENTS) else "\x1b[49m"
        out += after + fg(palette[name]) + ARROW
        visible += 1

    clock = (fg(palette["clock"]) + " " + CLOCK_START
             + bg(palette["clock"]) + fg(palette["clock_text"]) + on + " " + CLOCK + off
             + "\x1b[49m" + fg(palette["clock"]) + CLOCK_END)
    clock_width = 2 + 1 + len(CLOCK) + 1

    gap = width - visible - clock_width
    if gap >= 1:
        out += RESET + " " * gap + clock
    return out + RESET


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("config", nargs="?",
                        default=os.path.expanduser("~/.config/starship.wip.toml"))
    parser.add_argument("--bold", action="store_true", help="bold segment text")
    parser.add_argument("--width", type=int,
                        default=min(shutil.get_terminal_size().columns, 100) - 1)
    args = parser.parse_args()

    with open(args.config, "rb") as f:
        config = tomllib.load(f)
    palettes = config.get("palettes", {})
    active = config.get("palette")

    label_width = max(len(name) for name in palettes) + 4
    print()
    for name, palette in palettes.items():
        marker = "*" if name == active else " "
        label = f"{marker} {name}".ljust(label_width)
        print(label + line(palette, args.width - label_width, args.bold))
        print()
    if active:
        print(f"* active palette: {active}")


if __name__ == "__main__":
    main()
