# Prefer UK English and use UTF-8, but sort bytewise. Don't set LC_ALL: it
# overrides every LC_* variable, including LC_COLLATE.
set -xg LANG "en_GB.UTF-8"
set -xg LC_CTYPE "en_GB.UTF-8"
set -xg LC_MESSAGES "en_GB.UTF-8"
set -xg LC_COLLATE C

set -xg QUOTING_STYLE literal

fish_add_path --global --path --move \
        /usr/local/sbin


if status is-interactive
    if type -q dircolors
        set -xg LS_COLORS (dircolors -b $HOME/.dircolors | string match -rg "LS_COLORS='(.*)'")
    end
end
