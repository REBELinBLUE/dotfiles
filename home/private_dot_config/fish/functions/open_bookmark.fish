function open_bookmark --description "Opens the bookmark in Finder"
    if test (count $argv) -lt 1
        e_error "A bookmark name is required"
        return 1
    end
    set -l target (print_bookmark $argv[1]); or return 1
    if not test -d "$target"
        e_error "'$target' does not exist"
        return 1
    end
    open "$target"
end
