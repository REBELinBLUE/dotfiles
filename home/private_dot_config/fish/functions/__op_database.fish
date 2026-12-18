# TODO: Look at moving these to a fisher plugin?
function __op_database --argument-names type --description 'Pick a 1Password Database item of a type and print its connection details'
    # Used by the mycli and pgcli wrappers. Lists the Database items of the
    # given type (mysql or postgresql) in every signed-in 1Password account,
    # lets you pick one with fzf, then prints its server, port, database,
    # username and password, one per line (an empty line when not set).
    # Items tagged cli-hidden are left out.
    #
    # 1Password's item list doesn't include an item's database type, and
    # reading every item takes several seconds, so each type is cached in
    # ~/.cache/op-database-types.json under the item's id and version: an
    # item is only read again after it changes. The cache holds no
    # connection details.
    for cmd in op jq fzf
        if not type -q $cmd
            echo "$type: $cmd is not installed" >&2
            return 1
        end
    end

    set -l cache $HOME/.cache/op-database-types.json
    set -l types '{}'
    test -s $cache; and set types (string collect <$cache)

    set -l items
    set -l keys
    for account in (op account list --format json | jq -r '.[].url')
        set -l list (op item list --account $account --categories Database --format json 2>/dev/null |
            jq -c '[.[] | select((.tags // []) | index("cli-hidden") | not)]' | string collect)
        test -n "$list"; or continue
        set -a keys (printf '%s' $list | jq -r '.[] | .id + ":" + (.version | tostring)')

        # Read the type of any item not cached at its current version
        set -l missing (printf '%s' $list |
            jq -c --argjson types $types '[.[] | select($types[.id + ":" + (.version | tostring)] == null) | {id}]')
        if test "$missing" != '[]'
            set -l updated (printf '%s' $missing | op item get - --account $account --format json |
                jq -s --argjson types $types 'reduce .[] as $item ($types;
                    .[$item.id + ":" + ($item.version | tostring)] =
                        (first($item.fields[] | select(.id == "database_type") | .value) // ""))' |
                string collect)
            and set types $updated
        end

        set -a items (printf '%s' $list |
            jq -r --argjson types $types --arg type $type --arg account $account \
                '.[] | select($types[.id + ":" + (.version | tostring)] == $type) | [.title, .vault.name, $account, .id] | @tsv')
    end

    # Keep only the entries for items that still exist at their current version
    mkdir -p (path dirname $cache)
    printf '%s' $types | jq -c 'with_entries(select(.key as $key | $ARGS.positional | index($key)))' --args $keys >$cache

    if test (count $items) -eq 0
        echo "$type: no $type Database items in 1Password (items tagged cli-hidden are left out)" >&2
        return 1
    end

    # Pad the titles to the longest one so the vault names line up. fzf shows
    # only the first field (title and vault); the account and id stay hidden
    set -l width 0
    for item in $items
        set width (math "max($width, "(string split -f1 \t -- $item | string length --visible)")")
    end

    set -l lines
    # Sort by vault, then title, ignoring case
    for item in (printf '%s\n' $items | sort -t \t -k2,2f -k1,1f)
        set -l f (string split \t -- $item)
        set -a lines (string pad -r -w $width -- $f[1])"   $f[2]"\t$f[3]\t$f[4]
    end

    set -l choice (printf '%s\n' $lines |
        fzf --delimiter \t --with-nth 1 --exit-0 --prompt "$type> ")
    or return 1

    # Fields: the displayed title and vault, the account, the item id
    set -l fields (string split \t -- $choice)

    op item get $fields[3] --account $fields[2] --format json |
        jq -r '.fields as $fields
            | ("hostname", "port", "database", "username", "password") as $id
            | (first($fields[] | select(.id == $id) | .value) // "")'
end
