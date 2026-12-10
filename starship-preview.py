#!/usr/bin/env python3
"""Preview a Starship config's palettes by rendering the real prompt.

For each [palettes.*] table, runs Starship with a copy of the config that has
that palette active, so glyphs, spacing, styles and colours all come from the
config itself. Only the modules that apply in the chosen directory appear (a
tooling module needs a project in that language or tool, for example).

With --sample it renders from a throwaway demo project instead, so the
segments that depend on the directory all show: git with uncommitted changes,
the package version, Node (with a package.json "engines" range the running Node doesn't meet, to
show the mismatch marker), Terraform and Terragrunt, plus the battery, which
otherwise only shows below its threshold.

With --claude it renders the Claude Code status line instead
(`starship statusline claude-code`), fed sample session data at several
context and cost levels, to show how the usage colours change.

Run it in a real terminal (iTerm), not through Claude Code's `!`, which shows
the colour codes as text.

    python3 starship-preview.py                     # the chezmoi source config
    python3 starship-preview.py path/to/starship.toml
    python3 starship-preview.py --dir ~/some/project  # render from this directory
    python3 starship-preview.py --sample            # from a demo project
    python3 starship-preview.py --full              # every line, not just the first
    python3 starship-preview.py --width 120         # line width (default: window)
    python3 starship-preview.py --claude            # status line, active palette
    python3 starship-preview.py --claude --palette afterglow65
    python3 starship-preview.py --claude --all      # status line, every palette
"""

import argparse
import json
import os
import re
import shutil
import subprocess
import tempfile
import tomllib

ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")
RESET = "\x1b[0m"

# The chezmoi source of the Starship config, next to this script: the file being
# edited. The installed ~/.config copy only updates on `chezmoi apply`.
DEFAULT_CONFIG = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                              "home", "private_dot_config", "starship.toml")

# (label, context used %, session cost in USD): one of each usage colour for
# context (below 60%, 60%, 80%) and cost (below $1, $1, $5), plus mixes
SCENARIOS = [
    ("low", 12, 0.20),
    ("context 45%", 45, 0.80),
    ("cost $1+", 45, 2.50),
    ("context 60%+", 68, 0.80),
    ("both mid", 68, 3.10),
    ("context 80%+", 86, 3.10),
    ("cost $5+", 45, 7.40),
    ("both high", 92, 12.85),
]


def visible(text):
    return ANSI.sub("", text)


def with_palette(config_text, name):
    """The config with `name` as the active palette."""
    line = f'palette = "{name}"'
    if re.search(r"^palette\s*=", config_text, flags=re.M):
        return re.sub(r"^palette\s*=.*$", line, config_text, count=1, flags=re.M)
    # No palette key yet: top-level keys must come before the first table
    return line + "\n" + config_text


def env_for(config_path, directory):
    # Starship reads the directory to show from PWD and --path, not from the
    # process's working directory, so set all three
    return {**os.environ, "STARSHIP_CONFIG": config_path, "STARSHIP_SHELL": "",
            "PWD": directory}


def render_prompt(config_path, width, directory):
    result = subprocess.run(
        ["starship", "prompt", f"--terminal-width={width}", f"--path={directory}"],
        cwd=directory, env=env_for(config_path, directory),
        capture_output=True, text=True, check=True,
    )
    # Drop blank lines, such as the one add_newline puts first
    return [line for line in result.stdout.split("\n") if visible(line).strip()]


def session_data(directory, context, cost):
    """Sample stdin for the status line, shaped like Claude Code's."""
    window = 200_000
    used = window * context // 100
    return {
        "model": {"id": "claude-opus-5-5", "display_name": "Opus 5.5"},
        "effort": {"level": "high"},
        "cwd": directory,
        "workspace": {"current_dir": directory, "project_dir": directory},
        "cost": {
            "total_cost_usd": cost,
            "total_duration_ms": int(cost * 20 * 60_000) + 90_000,
            "total_api_duration_ms": int(cost * 8 * 60_000),
            "total_lines_added": int(cost * 300),
            "total_lines_removed": int(cost * 80),
        },
        "context_window": {
            "context_window_size": window,
            "used_percentage": context,
            "total_input_tokens": used,
            "total_output_tokens": used // 12,
            "current_usage": {"input_tokens": used, "output_tokens": 1_500},
        },
    }


def render_statusline(config_path, width, directory, context, cost):
    result = subprocess.run(
        ["starship", "statusline", "claude-code", f"--terminal-width={width}",
         f"--path={directory}"],
        input=json.dumps(session_data(directory, context, cost)),
        cwd=directory, env=env_for(config_path, directory),
        capture_output=True, text=True, check=True,
    )
    return [line for line in result.stdout.split("\n") if visible(line).strip()]


def make_sample(tmp):
    """A demo project: a git repo with uncommitted changes, an untracked file,
    a package version, Node with an unmet engines range, Terraform and
    Terragrunt."""
    root = os.path.join(tmp, "sample-project")
    os.mkdir(root)
    git = ["git", "-c", "user.name=preview", "-c", "user.email=preview@localhost",
           "-c", "init.defaultBranch=main", "-c", "commit.gpgsign=false"]
    files = {
        "package.json": '{"version": "1.0.0", "engines": {"node": "<1"}}\n',
        "main.tf": "",
        "terragrunt.hcl": "",
        "README.md": "one\ntwo\n",
    }
    for name, body in files.items():
        with open(os.path.join(root, name), "w", encoding="utf-8") as f:
            f.write(body)
    for cmd in (["init", "-q"], ["add", "."], ["commit", "-q", "-m", "sample"]):
        subprocess.run(git + cmd, cwd=root, check=True, capture_output=True)
    with open(os.path.join(root, "README.md"), "w", encoding="utf-8") as f:
        f.write("one\n2\nthree\n")
    open(os.path.join(root, "notes.txt"), "w").close()
    return root


def always_show_battery(config_text):
    """The config with every [[battery.display]] threshold at 100%, so the
    battery shows whatever the charge."""
    return re.sub(r"(\[\[battery\.display\]\][^\[]*?^threshold\s*=\s*)\d+",
                  r"\g<1>100", config_text, flags=re.M | re.S)


def write_config(tmp, config_text, name, sample=False):
    path = os.path.join(tmp, f"{name}.toml")
    text = with_palette(config_text, name)
    if sample:
        text = always_show_battery(text)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    return path


def preview_prompt(args, config_text, palettes, active, tmp):
    label_width = max(len(name) for name in palettes) + 4
    width = args.width - label_width - 1
    print()
    for name in palettes:
        path = write_config(tmp, config_text, name, args.sample)
        lines = render_prompt(path, width, args.dir)
        if not args.full:
            lines = lines[:1]
        marker = "*" if name == active else " "
        for i, line in enumerate(lines):
            label = f"{marker} {name}" if i == 0 else ""
            print(label.ljust(label_width) + line + RESET)
        # One line per palette sits tight; with --full, space each prompt out
        if args.full:
            print()
    if active:
        if not args.full:
            print()
        print(f"* active palette: {active}")


def preview_statusline(args, config_text, palettes, active, tmp):
    if args.all:
        chosen = palettes
    else:
        chosen = [args.palette or active or palettes[0]]
        if chosen[0] not in palettes:
            raise SystemExit(f"no palette {chosen[0]!r}; have: {', '.join(palettes)}")

    label_width = max(len(label) for label, _, _ in SCENARIOS) + 2
    width = args.width - label_width - 1
    for name in chosen:
        path = write_config(tmp, config_text, name, args.sample)
        print(f"\n{name}{' (active)' if name == active else ''}\n")
        for label, context, cost in SCENARIOS:
            for line in render_statusline(path, width, args.dir, context, cost):
                print(label.ljust(label_width) + line + RESET)
    print()


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("config", nargs="?", default=DEFAULT_CONFIG,
                        help="Starship config (default: the chezmoi source of "
                             "starship.toml)")
    parser.add_argument("--dir", default=os.getcwd(),
                        help="directory to render from (default: here)")
    parser.add_argument("--sample", action="store_true",
                        help="render from a demo project (git changes, package "
                             "version, Node with an unmet engines range, Terraform, Terragrunt) with "
                             "the battery always shown; overrides --dir")
    parser.add_argument("--full", action="store_true",
                        help="show every line of the prompt, not just the first")
    parser.add_argument("--width", type=int,
                        default=shutil.get_terminal_size().columns)
    parser.add_argument("--claude", action="store_true",
                        help="preview the Claude Code status line at several "
                             "context and cost levels")
    parser.add_argument("--palette",
                        help="with --claude: the palette to use (default: active)")
    parser.add_argument("--all", action="store_true",
                        help="with --claude: every palette")
    args = parser.parse_args()
    args.dir = os.path.abspath(os.path.expanduser(args.dir))
    if not os.path.isdir(args.dir):
        raise SystemExit(f"not a directory: {args.dir}")

    if not shutil.which("starship"):
        raise SystemExit("starship is not on PATH")

    with open(args.config, encoding="utf-8") as f:
        config_text = f.read()
    config = tomllib.loads(config_text)
    palettes = list(config.get("palettes", {}))
    if not palettes:
        raise SystemExit(f"no [palettes.*] tables in {args.config}")
    active = config.get("palette")

    if args.claude and "claude-code" not in config.get("profiles", {}):
        raise SystemExit(
            f"{args.config} has no [profiles] claude-code entry, so Starship would "
            "fall back to its plain built-in status line.")

    with tempfile.TemporaryDirectory() as tmp:
        if args.sample:
            args.dir = make_sample(tmp)
        if args.claude:
            preview_statusline(args, config_text, palettes, active, tmp)
        else:
            preview_prompt(args, config_text, palettes, active, tmp)


if __name__ == "__main__":
    main()
