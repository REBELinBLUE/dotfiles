#!/usr/bin/env python3
"""List the Starship modules and options that starship.toml doesn't use.

Compares the config with the JSON schema Starship publishes for each release,
so after an upgrade (or before one) it shows what isn't supported here yet:

- modules neither configured nor in a format string
- modules configured but missing from every format string, so never drawn
- top-level options, and options of the configured modules, that aren't set
  and so use Starship's default
- config keys the release doesn't know: removed, renamed or misspelt

An option left unset in many modules (detect_files, version_format, ...) is
summed up in one line; --all lists it under each module instead.

It ends with what changed since the baseline, starship-options.json: the list
as it was when last accepted with --update. Commit that file, so the next run
shows only what a new release (or an edit to the config) has added or removed.

The schema is downloaded from the release's tag on GitHub. By default that is
the installed version of Starship.

    python3 starship-options.py                      # against the installed version
    python3 starship-options.py --release latest     # against the newest release
    python3 starship-options.py --release 1.28.1     # against a given release
    python3 starship-options.py --since 1.27.0       # only what was added after 1.27.0
    python3 starship-options.py --update             # accept the list as the new baseline
    python3 starship-options.py --all                # don't sum up common options
    python3 starship-options.py path/to/starship.toml
"""

import argparse
import json
import re
import subprocess
import sys
import tomllib
import urllib.error
import urllib.request
from collections import Counter
from pathlib import Path

DEFAULT_CONFIG = Path(__file__).resolve().parent.parent / "home/private_dot_config/starship.toml"
BASELINE = Path(__file__).resolve().with_suffix(".json")
SCHEMA_URL = "https://raw.githubusercontent.com/starship/starship/v{}/.github/config-schema.json"
LATEST_URL = "https://github.com/starship/starship/releases/latest"
# An option unset in at least this many modules is summed up in one line
COMMON = 10
# Tables of user-named entries, each entry a module of its own: [custom.name]
NAMED_MODULES = ("custom", "env_var")


def fetch(url):
    try:
        return urllib.request.urlopen(url, timeout=30)
    except urllib.error.HTTPError as e:
        sys.exit(f"{url}: HTTP {e.code} (is that a Starship release?)" if e.code == 404 else f"{url}: HTTP {e.code}")
    except OSError as e:
        sys.exit(f"{url}: {e}")


def installed_version():
    try:
        out = subprocess.run(["starship", "--version"], capture_output=True, text=True, check=True).stdout
    except (OSError, subprocess.CalledProcessError):
        sys.exit("can't run starship to get its version: pass --release")
    return re.search(r"\d+\.\d+\.\d+", out).group()


def latest_version():
    # Redirects to .../releases/tag/v1.2.3
    with fetch(LATEST_URL) as response:
        return response.url.rsplit("/v", 1)[-1]


def resolve(schema, node):
    """Follow $ref, which older schemas wrap in a one-item allOf."""
    while True:
        if len(node.get("allOf", [])) == 1:
            node = node["allOf"][0]
        elif "$ref" in node:
            target = schema
            for part in node["$ref"].removeprefix("#/").split("/"):
                target = target[part]
            node = target
        else:
            return node


def load_schema(version):
    """Return (top-level options, {module: its options}) for a release."""
    with fetch(SCHEMA_URL.format(version)) as response:
        schema = json.load(response)
    options, modules = set(), {}
    for name, node in schema["properties"].items():
        if name in NAMED_MODULES:
            entry = resolve(schema, node).get("additionalProperties")
            node = entry if isinstance(entry, dict) else {}
        properties = resolve(schema, node).get("properties")
        if properties or name in NAMED_MODULES:
            modules[name] = set(properties or ())
        else:
            options.add(name)
    if not modules:
        sys.exit(f"found no modules in the {version} schema: its layout may have changed")
    return options, modules


def configured_modules(config, modules):
    """Yield (label, schema name, table) for each module table in the config."""
    for name, table in config.items():
        if name not in modules or not isinstance(table, dict):
            continue
        if name in NAMED_MODULES:
            for entry, value in table.items():
                if isinstance(value, dict):
                    yield f"{name}.{entry}", name, value
        else:
            yield name, name, table


def modules_in_formats(config, modules):
    """Return the modules drawn by the prompt, right prompt or a profile."""
    formats = [config.get("format", "$all"), config.get("right_format", ""), *config.get("profiles", {}).values()]
    # $name, ${name} or ${custom.name}; skipping escaped \$
    used = set(re.findall(r"(?<!\\)\$\{?([\w.]+)", "\n".join(formats)))
    if "all" in used:
        # $all has every module, near enough: a few have to be named
        return set(modules), used
    return {name.split(".")[0] for name in used}, used


def section(title, lines):
    if lines:
        print(f"\n{title} ({len(lines)})")
        for line in lines:
            print(f"  {line}")


def compare_baseline(current):
    """Print how the lists differ from the baseline."""
    try:
        baseline = json.loads(BASELINE.read_text())
    except FileNotFoundError:
        print(f"\nNo baseline yet: run with --update to create {BASELINE.name}")
        return
    except (OSError, json.JSONDecodeError) as e:
        sys.exit(f"{BASELINE}: {e}")
    changed = False
    for key, added_title, removed_title in (
        ("unused", "NEW since the baseline", "No longer listed (now used, or dropped by Starship)"),
        ("unknown", "NEWLY UNKNOWN to Starship since the baseline", "No longer unknown"),
    ):
        old, new = set(baseline.get(key, [])), set(current[key])
        section(added_title, sorted(new - old))
        section(removed_title, sorted(old - new))
        changed = changed or old != new
    recorded = f"the baseline (Starship {baseline.get('starship')})"
    if changed:
        print(f"\nChanged since {recorded}. Run with --update to accept.")
    else:
        print(f"\nNo changes since {recorded}.")


def main():
    parser = argparse.ArgumentParser(description="List the Starship modules and options that starship.toml doesn't use.")
    parser.add_argument("config", nargs="?", type=Path, default=DEFAULT_CONFIG, help="default: the chezmoi source")
    parser.add_argument("--release", metavar="VERSION", help="release to compare with, or 'latest' (default: the installed one)")
    parser.add_argument("--since", metavar="VERSION", help="only show what was added after this release")
    parser.add_argument("--all", action="store_true", help="list common options under each module")
    parser.add_argument("--update", action="store_true", help=f"write the current list to {BASELINE.name}")
    args = parser.parse_args()
    # The baseline is the full list for the repo's own config
    own_config = args.config.resolve() == DEFAULT_CONFIG
    if args.update and (args.since or not own_config):
        parser.error("--update can't be used with --since or another config")

    try:
        config = tomllib.loads(args.config.read_text())
    except (OSError, tomllib.TOMLDecodeError) as e:
        sys.exit(f"{args.config}: {e}")

    if args.release == "latest":
        version = latest_version()
    else:
        version = (args.release or installed_version()).removeprefix("v")
    options, modules = load_schema(version)

    old_options, old_modules = set(), {}
    if args.since:
        old_options, old_modules = load_schema(args.since.removeprefix("v"))

    tables = list(configured_modules(config, modules))
    in_formats, used = modules_in_formats(config, modules)
    configured = {name for _, name, _ in tables}

    missing = sorted(set(modules) - configured - in_formats - set(old_modules))
    unset_top = sorted(options - set(config) - old_options)
    unset = {
        label: sorted(modules[name] - set(table) - old_modules.get(name, set()))
        for label, name, table in tables
    }

    print(f"{args.config}\ncompared with Starship {version}" + (f", additions since {args.since}" if args.since else ""))
    section("Modules not used", missing)
    if not args.since:
        # A [custom.x] table is drawn by ${custom.x}, or all of them by $custom
        section("Modules configured but not in any format", sorted(
            label for label, name, _ in tables if name not in in_formats
            or (label != name and "all" not in used and not {label, name} & used)
        ))
    section("Top-level options not set", unset_top)

    counts = Counter(option for names in unset.values() for option in names)
    common = set() if args.all else {option for option, n in counts.items() if n >= COMMON}
    section("Modules with options not set", [
        f"{label}: {', '.join(rest)}"
        for label, names in sorted(unset.items())
        if (rest := [option for option in names if option not in common])
    ])
    section("Options not set in many modules (--all lists them)", [
        f"{option}: {counts[option]} modules" for option in sorted(common)
    ])

    unknown = [key for key in config if key not in options and key not in modules]
    unknown += [f"{label}.{key}" for label, name, table in tables for key in table if key not in modules[name]]
    section(f"In the config but unknown to Starship {version}", sorted(unknown))

    if not (missing or unset_top or counts or unknown):
        print("\nNothing to add.")

    if args.since or not own_config:
        return
    current = {
        "starship": version,
        "unused": sorted(missing + unset_top + [f"{label}.{option}" for label, names in unset.items() for option in names]),
        "unknown": sorted(unknown),
    }
    if args.update:
        BASELINE.write_text(json.dumps(current, indent=2) + "\n")
        print(f"\nWrote the baseline to {BASELINE}")
    else:
        compare_baseline(current)


if __name__ == "__main__":
    main()
