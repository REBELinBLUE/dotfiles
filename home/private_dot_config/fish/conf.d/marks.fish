# Interactive only
status is-interactive; or return

# Copyright 2013 Kunal Sarkhel
#
# Licensed under the Apache License, Version 2.0 (the "License"); you may not
# use this file except in compliance with the License.  You may obtain a copy
# of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
# WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.  See the
# License for the specific language governing permissions and limitations under
# the License.

# Fishmarks:
# Save and jump to commonly used directories
#
# Fishmarks is a a clone of bashmarks for the Fish shell. Fishmarks is
# compatible with your existing bashmarks and bookmarks added using fishmarks
# are also available in bashmarks.

# Modified by Stephen Ball to use my helper functions, and to parse $SDIRS
# in-process rather than sourcing it into the environment with sed/env/cut

if not set -q SDIRS
    set -gx SDIRS $HOME/.sdirs
end

test -e $SDIRS; or touch $SDIRS

if not set -q NO_FISHMARKS_COMPAT_ALIASES
    alias s save_bookmark
    alias g go_to_bookmark
    alias p print_bookmark
    alias d delete_bookmark
    alias l list_bookmarks
    alias o open_bookmark
end

# Prints "name<TAB>path" for each bookmark, with a leading $HOME expanded
function _marks_read
    test -r $SDIRS; or return 0
    string match -rg '^export DIR_(\w+)="?(.*?)"?$' <$SDIRS | while read -l name; and read -l path
        printf '%s\t%s\n' $name (string replace -r '^\$HOME' -- $HOME $path)
    end
end

# Prints the bookmark names, used by the completions
function _marks_names
    _marks_read | string split -f1 \t
end

# Prints the path of the named bookmark, or fails if it doesn't exist
function _marks_path
    for line in (_marks_read)
        set -l parts (string split -m1 \t -- $line)
        if test "$parts[1]" = "$argv[1]"
            echo $parts[2]
            return 0
        end
    end
    return 1
end

# Rewrites $SDIRS without the named bookmark, then appends any extra lines given.
# Always ends the file with a newline.
function _marks_write --argument-names name
    set -l lines (string match -rv -- "^export DIR_$name=" <$SDIRS) $argv[2..]
    if set -q lines[1]
        printf '%s\n' $lines >$SDIRS
    else
        true >$SDIRS
    end
end

function _valid_bookmark
    test -n "$argv[1]"; and _marks_path $argv[1] >/dev/null
end

function save_bookmark --description "Save the current directory as a bookmark"
    set -l bn $argv[1]
    if test (count $argv) -lt 1
        set bn (path basename $PWD)
    end
    if not string match -qr '^\w+$' -- $bn
        e_error "Bookmark names may only contain alphanumeric characters and underscores."
        return 1
    end
    set -l dir (string replace -r -- '^'(string escape --style=regex $HOME) '$HOME' $PWD)
    _marks_write $bn "export DIR_$bn=\"$dir\""
end

function go_to_bookmark --description "Changes to the directory associated with a bookmark"
    if test (count $argv) -lt 1
        e_error "A bookmark name is required"
        return 1
    end
    _check_help $argv[1]; and return 0
    set -l target (_marks_path $argv[1])
    if test -z "$target"
        e_error "'$argv[1]' bookmark does not exist"
        return 1
    end
    if test -d "$target"
        cd "$target"
    else
        e_error "'$target' does not exist"
        return 1
    end
end

function print_bookmark --description "Print the directory associated with a bookmark"
    if test (count $argv) -lt 1
        e_error "A bookmark name is required"
        return 1
    end
    _check_help $argv[1]; and return 0
    _marks_path $argv[1]
end

function delete_bookmark --description "Delete a bookmark"
    if test (count $argv) -lt 1
        e_error "A bookmark name is required"
        return 1
    end
    if not _valid_bookmark $argv[1]
        e_error "bookmark '$argv[1]' does not exist"
        return 1
    end
    _marks_write $argv[1]
end

function open_bookmark --description "Opens the bookmark in Finder"
    if test (count $argv) -lt 1
        e_error "A bookmark name is required"
        return 1
    end
    _check_help $argv[1]; and return 0
    set -l target (_marks_path $argv[1])
    if test -z "$target"
        e_error "'$argv[1]' bookmark does not exist"
        return 1
    end
    if test -d "$target"
        open "$target"
    else
        e_error "'$target' does not exist"
        return 1
    end
end

function list_bookmarks --description "List all available bookmarks"
    _check_help $argv[1]; and return 0
    echo 'Available bookmarks:'
    echo ''
    for line in (_marks_read | sort)
        e_tabbed (string split -m1 \t -- $line)
    end
end

function _check_help
    if test (count $argv) -lt 1
        return 1
    end
    if contains -- $argv[1] -h -help --help
        echo 'Possible commands:'
        echo ''
        e_tabbed 's <bookmark_name>' 'Saves the current directory as "bookmark_name"'
        e_tabbed 'g <bookmark_name>' 'Changes to the directory associated with "bookmark_name"'
        e_tabbed 'o <bookmark_name>' 'Opens the directory associated with "bookmark_name" in Finder'
        e_tabbed 'p <bookmark_name>' 'Prints the directory associated with "bookmark_name"'
        e_tabbed 'd <bookmark_name>' 'Deletes the bookmark'
        e_tabbed 'l' 'Lists all available bookmarks'

        return 0
    end
    return 1
end

# Completions read $SDIRS each time they're shown, so they're never stale
for cmd in print_bookmark delete_bookmark open_bookmark go_to_bookmark
    complete -c $cmd -f -a '(_marks_names)'
end
if not set -q NO_FISHMARKS_COMPAT_ALIASES
    for cmd in p d g o
        complete -c $cmd -f -a '(_marks_names)'
    end
end
