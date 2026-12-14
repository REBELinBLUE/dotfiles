# Cache LS_COLORS: dircolors is ~7ms a run, so only re-run it when
# ~/.dircolors is newer than the cache (or the cache is missing/empty)
if status is-interactive; and type -q dircolors
    set -l src $HOME/.dircolors
    set -l cache $HOME/.cache/fish/ls_colors

    if not test -s $cache; or test $src -nt $cache
        mkdir -p (path dirname $cache)
        dircolors -b $src | string match -rg "LS_COLORS='(.*)'" >$cache
    end

    read -gx LS_COLORS <$cache
end
