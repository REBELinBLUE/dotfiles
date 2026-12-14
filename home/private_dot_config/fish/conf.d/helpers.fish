# Interactive only
status is-interactive; or return

function e_arrow
    printf '➜ %s\n' "$argv"
end

function e_header
    printf '%s\n==========  %s  ==========%s\n' (set_color magenta -o) "$argv" (set_color normal)
end

function e_error
    printf '%s✖ %s%s\n' (set_color red) "$argv" (set_color normal)
end

function e_success
    printf '%s✔ %s%s\n' (set_color green) "$argv" (set_color normal)
end

function e_warning
    printf '%s➜ %s%s\n' (set_color yellow) "$argv" (set_color normal)
end

function e_underline
    printf '%s%s%s\n' (set_color -u -o) "$argv" (set_color normal)
end

function e_bold
    printf '%s%s%s\n' (set_color -o) "$argv" (set_color normal)
end

function e_note
    set -l note (set_color -o blue)
    printf '%s%sNote%s%s: %s%s\n' (set_color -u) $note (set_color normal) $note "$argv" (set_color normal)
end

function e_tabbed
    printf '%s%-30s%s%s\n' (set_color yellow) "$argv[1]" (set_color normal) "$argv[2]"
end

# Ask a y/n question; the answer is in $REPLY, test it with is_confirmed
function seek_confirmation
    echo
    read -g -n 1 -P (set_color -o)"$argv"(set_color normal)" (y/n) " REPLY
end

function is_confirmed
    string match -qr '^[Yy]$' -- "$REPLY"
end

function e_help
    e_header "I am a header message - e_header"
    e_success "I am a success message - e_success"
    e_error "I am an error message - e_error"
    e_warning "I am a warning message - e_warning"
    e_underline "I am underlined text - e_underline"
    e_bold "I am bold text - e_bold"
    e_note "I am a note - e_note"
    e_tabbed "I am a tabbed item" "e_tabbed"
end
