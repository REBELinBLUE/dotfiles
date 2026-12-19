#!/usr/bin/env python3
"""Preview a Starship config by rendering the real prompt.

Runs Starship with the config, so glyphs, spacing, styles and colours all come
from the config itself.

By default it is a live preview: the prompt as it would draw in the current
directory (or --dir), with your real environment. Only the modules that apply
there appear (a tooling module needs a project in that language or tool, for
example).

With --sample it renders a set of made-up states instead, one labelled prompt
each, from throwaway demo directories: a git repo with changes, an upstream
branch with another name, a detached HEAD, a rebase in progress, a failed and
slow command, background jobs, a read-only and a deeply nested directory, a
Python virtualenv, a Gradle/Java project, a direnv .envrc that isn't allowed,
an aws-vault session with its time left, meson devenv, SSH and the battery.

With --claude it renders the Claude Code status line instead
(`starship statusline claude-code`), fed sample session data at several
context and cost levels, to show how the usage colours change. The directory
and git parts come from --dir, or from the demo repo with --sample.

Run it in a real terminal (iTerm), not through Claude Code's `!`, which shows
the colour codes as text.

    python3 starship-preview.py                     # live: the prompt here
    python3 starship-preview.py path/to/starship.toml
    python3 starship-preview.py --dir ~/some/project  # live, from this directory
    python3 starship-preview.py --full              # live, every line
    python3 starship-preview.py --sample            # labelled sample states
    python3 starship-preview.py --width 120         # line width (default: window)
    python3 starship-preview.py --claude            # the Claude Code status line
    python3 starship-preview.py --claude --sample   # ... from the demo repo
"""

import argparse
import datetime
import json
import os
import sys
import re
import shutil
import subprocess
import tempfile
import tomllib

ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")
RESET = "\x1b[0m"

# The chezmoi source of the Starship config, in the repo root above this script's
# docs/ folder: the file being edited. The installed ~/.config copy only updates
# on `chezmoi apply`.
DEFAULT_CONFIG = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "home", "private_dot_config", "starship.toml")

# Claude Code status line: (label, context used %, session cost in USD): one of
# each usage colour for context (below 60%, 60%, 80%) and cost (below $1, $1,
# $5), plus mixes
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

def expires_in(minutes):
    """An AWS_SESSION_EXPIRATION value `minutes` from now, as aws-vault sets."""
    when = datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(
        minutes=minutes)
    return when.strftime("%Y-%m-%dT%H:%M:%SZ")


# Prompt samples for --sample: (label, demo directory, extra environment,
# extra `starship prompt` arguments). Directories are made by make_samples.
# Every sample starts from a clean environment (see SCRUBBED_ENV), so the rows
# only differ in what each one sets. _BATTERY picks the config copy with the
# battery always shown.
PROMPT_SAMPLES = [
    ("repo with changes", "repo", {}, []),
    ("upstream differs", "upstream", {}, []),
    ("detached head", "detached", {}, []),
    ("rebase in progress", "rebase", {}, []),
    ("command failed, 5s", "repo", {}, ["--status=1", "--cmd-duration=5300"]),
    ("ctrl-c, 2 jobs", "plain", {}, ["--status=130", "--jobs=2"]),
    ("read-only dir", "readonly", {}, []),
    ("deep path", "deep", {}, []),
    ("python venv", "python", {"VIRTUAL_ENV": "/tmp/project/.venv"}, []),
    ("gradle + java", "gradle", {}, []),
    ("direnv not allowed", "direnv", {}, []),
    ("aws-vault session", "plain",
     {"AWS_VAULT": "dev", "AWS_REGION": "eu-west-2", "AWS_ACCESS_KEY_ID": "x",
      "AWS_SESSION_EXPIRATION": expires_in(45)}, []),
    ("meson devenv", "plain",
     {"MESON_DEVENV": "1", "MESON_PROJECT_NAME": "demo"}, []),
    ("over ssh", "plain",
     {"SSH_CONNECTION": "10.0.0.2 50000 10.0.0.1 22", "SSH_TTY": "/dev/ttys001"}, []),
    ("battery shown", "plain", {"_BATTERY": "1"}, []),
]

# Removed from the environment for --sample, so the real session doesn't leak
# into every row (an active virtualenv, an aws-vault session, SSH)
SCRUBBED_ENV = ["VIRTUAL_ENV", "CONDA_DEFAULT_ENV", "SSH_CONNECTION",
                "SSH_CLIENT", "SSH_TTY", "AWS_VAULT", "AWS_PROFILE",
                "AWS_DEFAULT_PROFILE", "AWS_REGION", "AWS_DEFAULT_REGION",
                "AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "AWS_SESSION_TOKEN",
                "DIRENV_DIR", "DIRENV_FILE", "DIRENV_DIFF", "DIRENV_WATCHES"]


def visible(text):
    return ANSI.sub("", text)


def env_for(config_path, directory, extra=None, sample_home=None):
    # Starship reads the directory to show from PWD and --path, not from the
    # process's working directory, so set all three
    env = {**os.environ, "STARSHIP_CONFIG": config_path, "STARSHIP_SHELL": "",
           "PWD": directory}
    if sample_home:
        for name in SCRUBBED_ENV:
            env.pop(name, None)
        env["SHLVL"] = "1"
        # The demo directories live in sample_home, so with HOME pointing there
        # they show as ~/plain and so on rather than a long temporary path.
        # Keep the real kube and AWS config, which are found through HOME
        real_home = os.path.expanduser("~")
        env.setdefault("KUBECONFIG", os.path.join(real_home, ".kube", "config"))
        env.setdefault("AWS_CONFIG_FILE", os.path.join(real_home, ".aws", "config"))
        env["HOME"] = sample_home
    env.update(extra or {})
    return env


def render_prompt(config_path, width, directory, extra_env=None, args=(),
                  sample_home=None):
    """The prompt's lines, with the right prompt (right_format) drawn at the
    right edge of the last one, the input line, as the shell would."""
    def run(*extra):
        return subprocess.run(
            ["starship", "prompt", *extra, f"--terminal-width={width}",
             f"--path={directory}", *args],
            cwd=directory,
            env=env_for(config_path, directory, extra_env, sample_home),
            capture_output=True, text=True, check=True,
        ).stdout

    # Drop blank lines, such as the one add_newline puts first
    lines = [line for line in run().split("\n") if visible(line).strip()]
    right = run("--right").rstrip("\n")
    if lines and visible(right).strip():
        gap = max(1, width - len(visible(lines[-1])) - len(visible(right)))
        lines[-1] = lines[-1] + RESET + " " * gap + right
    return lines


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


def write_files(root, files):
    for name, body in files.items():
        path = os.path.join(root, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(body)


def git(root, *cmd, env=None):
    subprocess.run(
        ["git", "-c", "user.name=preview", "-c", "user.email=preview@localhost",
         "-c", "init.defaultBranch=main", "-c", "commit.gpgsign=false", *cmd],
        cwd=root, check=True, capture_output=True, env=env)


def make_git_repo(parent, name, commits=1):
    """An empty git repo with `commits` empty commits on main."""
    root = os.path.join(parent, name)
    os.mkdir(root)
    git(root, "init", "-q")
    for i in range(commits):
        git(root, "commit", "-q", "--allow-empty", "-m", f"commit {i + 1}")
    return root


def make_repo(tmp):
    """A demo project: a git repo with uncommitted changes, an untracked file,
    a package version, Node with an unmet engines range, Terraform and
    Terragrunt."""
    root = os.path.join(tmp, "sample-project")
    os.mkdir(root)
    write_files(root, {
        "package.json": '{"version": "1.0.0", "engines": {"node": "<1"}}\n',
        "main.tf": "",
        "terragrunt.hcl": "",
        "README.md": "one\ntwo\n",
    })
    git(root, "init", "-q")
    git(root, "add", ".")
    git(root, "commit", "-q", "-m", "sample")
    write_files(root, {"README.md": "one\n2\nthree\n", "notes.txt": ""})
    return root


def make_git_states(home):
    """Repos for the git samples: a branch whose upstream has another name, a
    detached HEAD and a rebase stopped part way."""
    upstream = make_git_repo(home, "upstream")
    git(upstream, "checkout", "-q", "-b", "feature")
    git(upstream, "branch", "-q", "--set-upstream-to=main")

    detached = make_git_repo(home, "detached")
    git(detached, "checkout", "-q", "--detach")

    # Rebase two commits, stopping at the first (every "pick" made "edit"),
    # so git_state shows REBASING 1/2
    rebase = make_git_repo(home, "rebase", commits=3)
    editor = (f"{sys.executable} -c \"import re, sys; p = sys.argv[1]; "
              "t = open(p).read(); "
              "open(p, 'w').write(re.sub('^pick', 'edit', t, flags=re.M))\"")
    git(rebase, "rebase", "-q", "-i", "HEAD~2",
        env={**os.environ, "GIT_SEQUENCE_EDITOR": editor})
    return {"upstream": upstream, "detached": detached, "rebase": rebase}


def make_samples(tmp):
    """The demo directories PROMPT_SAMPLES render from, by name, all in a
    stand-in home directory (dirs["home"])."""
    home = os.path.join(tmp, "home")
    os.mkdir(home)
    dirs = {"home": home, "repo": make_repo(home), **make_git_states(home)}
    simple = {
        "plain": {},
        "readonly": {},
        "deep": {},
        "python": {"main.py": ""},
        "gradle": {
            "build.gradle.kts": "",
            "settings.gradle.kts": "",
            "gradle/wrapper/gradle-wrapper.properties":
                "distributionUrl=https\\://services.gradle.org/distributions/"
                "gradle-8.10-bin.zip\n",
        },
        "direnv": {".envrc": "export SAMPLE=1\n"},
    }
    for name, files in simple.items():
        root = os.path.join(home, name)
        os.mkdir(root)
        write_files(root, files)
        dirs[name] = root
    # Deeper than truncation_length, so the path is shortened
    dirs["deep"] = os.path.join(dirs["deep"], "one", "two", "three", "four", "five")
    os.makedirs(dirs["deep"])
    # Not writable, for the read-only lock; made writable again in cleanup()
    os.chmod(dirs["readonly"], 0o555)
    return dirs


def cleanup(dirs):
    """Make the read-only directory writable again, so the temporary
    directory can be removed."""
    if dirs and "readonly" in dirs:
        os.chmod(dirs["readonly"], 0o755)


def always_show_battery(config_text):
    """The config with every [[battery.display]] threshold at 100%, so the
    battery shows whatever the charge."""
    return re.sub(r"(\[\[battery\.display\]\][^\[]*?^threshold\s*=\s*)\d+",
                  r"\g<1>100", config_text, flags=re.M | re.S)


def write_config(tmp, name, text):
    path = os.path.join(tmp, f"{name}.toml")
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    return path


def preview_live(args, path):
    lines = render_prompt(path, args.width, args.dir)
    if not args.full:
        lines = lines[:1]
    print()
    for line in lines:
        print(line + RESET)
    print()


def preview_samples(args, path, battery_path, dirs):
    label_width = max(len(label) for label, _, _, _ in PROMPT_SAMPLES) + 2
    width = args.width - label_width - 1
    print()
    for label, dir_name, extra_env, extra_args in PROMPT_SAMPLES:
        env = dict(extra_env)
        config = battery_path if env.pop("_BATTERY", None) else path
        lines = render_prompt(config, width, dirs[dir_name], env, extra_args,
                              sample_home=dirs["home"])
        # Both lines: the second has the command result, jobs and so on
        for i, line in enumerate(lines):
            print((label if i == 0 else "").ljust(label_width) + line + RESET)
    print()


def preview_statusline(args, path):
    label_width = max(len(label) for label, _, _ in SCENARIOS) + 2
    width = args.width - label_width - 1
    print()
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
                        help="directory for the live preview (default: here)")
    parser.add_argument("--sample", action="store_true",
                        help="render labelled sample states from demo "
                             "directories instead of the live prompt; with "
                             "--claude, use the demo repo")
    parser.add_argument("--full", action="store_true",
                        help="live preview: show every line of the prompt, not "
                             "just the first")
    parser.add_argument("--width", type=int,
                        default=shutil.get_terminal_size().columns)
    parser.add_argument("--claude", action="store_true",
                        help="preview the Claude Code status line at several "
                             "context and cost levels")
    args = parser.parse_args()
    args.dir = os.path.abspath(os.path.expanduser(args.dir))
    if not os.path.isdir(args.dir):
        raise SystemExit(f"not a directory: {args.dir}")

    if not shutil.which("starship"):
        raise SystemExit("starship is not on PATH")

    with open(args.config, encoding="utf-8") as f:
        config_text = f.read()
    config = tomllib.loads(config_text)

    if args.claude and "claude-code" not in config.get("profiles", {}):
        raise SystemExit(
            f"{args.config} has no [profiles] claude-code entry, so Starship would "
            "fall back to its plain built-in status line.")

    with tempfile.TemporaryDirectory() as tmp:
        path = write_config(tmp, "starship", config_text)
        dirs = None
        try:
            if args.claude:
                if args.sample:
                    args.dir = make_repo(tmp)
                preview_statusline(args, path)
            elif args.sample:
                dirs = make_samples(tmp)
                battery_path = write_config(tmp, "battery",
                                            always_show_battery(config_text))
                preview_samples(args, path, battery_path, dirs)
            else:
                preview_live(args, path)
        finally:
            cleanup(dirs)


if __name__ == "__main__":
    main()
