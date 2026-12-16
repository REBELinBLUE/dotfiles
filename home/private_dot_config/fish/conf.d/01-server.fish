# Prefer UK English and use UTF-8, if the locale has been generated. Linux
# lists it as en_GB.utf8.
if locale -a 2>/dev/null | string match -qir '^en_GB\.utf-?8$'
    set -xg LANG "en_GB.UTF-8"
    set -xg LC_CTYPE "en_GB.UTF-8"
    set -xg LC_MESSAGES "en_GB.UTF-8"
end

set -xg EDITOR "nano -w"