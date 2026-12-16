# Sort bytewise. Don't set LC_ALL anywhere: it would override this.
set -xg LC_COLLATE C

set -xg QUOTING_STYLE literal

fish_add_path --global --path --move /usr/local/sbin
