#!/usr/bin/env bash
# Check every shell script in the repo with bash -n and shellcheck, and every
# fish file with fish --no-execute (skipped with a warning if fish isn't installed).
#
# Templates under home/ are rendered with `chezmoi execute-template` first, once
# per machine profile, so each profile's branches are checked. Defaults to the
# profiles this OS can have (darwin: work and personal, linux: server,
# windows: windows); pass
# profile names to choose. 1Password reads return placeholders (scripts/op-stub),
# so nothing prompts for sign-in.
#
# Files that aren't templates are checked once. old/ is skipped: nothing uses it.
#
# Used by .githooks/pre-commit and .github/workflows/lint.yml

set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo"

for cmd in chezmoi shellcheck; do
    command -v "$cmd" >/dev/null || { echo "lint: $cmd is not installed" >&2; exit 1; }
done

if (( $# )); then
    profiles=("$@")
elif [ "$(uname)" = Darwin ]; then
    profiles=(work personal)
elif [[ "$(uname)" == MINGW* || "$(uname)" == MSYS* ]]; then
    profiles=(windows)
else
    profiles=(server)
fi

have_fish=1
if ! command -v fish >/dev/null; then
    echo "lint: fish is not installed, skipping fish files" >&2
    have_fish=0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

failed=0

# A shell shebang (sh or bash). Templates can put directives before it, so
# candidates are found by matching any line, and the rendered output is checked
is_shell() { grep -qE '^#!.*[/ ](ba)?sh( |$)' "$1"; }

# A fish file: by extension, or by a fish shebang
is_fish() { [[ "$1" == *.fish || "$1" == *.fish.tmpl ]] || grep -qE '^#!.*[/ ]fish( |$)' "$1"; }

check() {
    local file="$1" label="$2"

    if [ "$(head -c 2 "$file")" != '#!' ]; then
        # chezmoi runs scripts directly, so a shebang that isn't on line 1 fails with "exec format error"
        echo "$label: shebang is not on the first line" >&2
        failed=1
        return
    fi

    bash -n "$file" || failed=1
    shellcheck --severity=warning "$file" || failed=1
}

check_fish() {
    (( have_fish )) || return 0
    fish --no-execute "$1" || failed=1
}

# Check a file as shell or fish, going by the source file's name and content
check_any() {
    local source="$1" file="$2" label="$3"

    if is_fish "$source"; then
        check_fish "$file"
    elif is_shell "$source"; then
        check "$file" "$label"
    fi
}

# No mapfile: macOS's /bin/bash is 3.2
files=()
while IFS= read -r file; do
    files+=("$file")
done < <(git ls-files --cached --others --exclude-standard)

# Files that aren't templates are the same for every profile: check them once
for file in "${files[@]}"; do
    [[ "$file" == old/* || "$file" == *.tmpl ]] && continue
    [ -f "$file" ] || continue
    check_any "$file" "$file" "$file"
done

for profile in "${profiles[@]}"; do
    config="$tmp/$profile/chezmoi.toml"
    mkdir -p "$tmp/$profile/dest"

    # The values .chezmoi.toml.tmpl would prompt for. workGithubOrg is set so the
    # work-org branches render too
    cat > "$config" <<EOF
[data]
    machine = "$profile"
    adminUser = ""
    workGithubOrg = "lint-org"

[onepassword]
    command = "$repo/scripts/op-stub"
EOF

    for file in "${files[@]}"; do
        [[ "$file" == home/*.tmpl ]] || continue
        [ -f "$file" ] || continue
        is_shell "$file" || is_fish "$file" || continue

        # Rendered to the source path, so shellcheck's messages name the source file
        out="$tmp/$profile/$file"
        mkdir -p "$(dirname "$out")"

        if ! chezmoi --source "$repo/home" --config "$config" --destination "$tmp/$profile/dest" \
            execute-template <"$file" >"$out"; then
            echo "$file ($profile): template failed to render" >&2
            failed=1
            continue
        fi

        # An empty render means the script is turned off for this profile
        grep -q '[^[:space:]]' "$out" || continue

        pushd "$tmp/$profile" >/dev/null
        check_any "$file" "$file" "$file ($profile)"
        popd >/dev/null
    done
done

if (( failed )); then
    echo "lint: failed" >&2
    exit 1
fi

echo "lint: ok (${profiles[*]})"
