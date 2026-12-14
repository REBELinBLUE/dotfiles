if status is-interactive
    if type -q dircolors
        set -xg LS_COLORS (dircolors -b $HOME/.dircolors | string match -rg "LS_COLORS='(.*)'")
    end
end
