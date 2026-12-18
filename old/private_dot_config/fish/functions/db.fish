# need to add to brewfile
# Command-line fuzzy finder (used by the db fish function)
# brew 'fzf'
# and add to ignore file

function db --description 'Connect to a database whose details are stored in 1Password'
    # Lists the Database items in every signed-in 1Password account,
    # picks one with fzf (any arguments pre-fill the search, and a search that
    # matches one item connects without asking), then opens pgcli or mycli with its server, port,
    # database and username. The password is passed in an environment variable,
    # never on the command line or on disk.
    for cmd in op jq fzf
        if not type -q $cmd
            echo "db: $cmd is not installed" >&2
            return 1
        end
    end

    set -l items
    for account in (op account list --format json | jq -r '.[].url')
        set -a items (op item list --account $account --categories Database --format json 2>/dev/null |
            jq -r --arg account $account '.[] | [.title, .vault.name, $account, .id] | @tsv')
    end

    if test (count $items) -eq 0
        echo "db: no Database items in 1Password" >&2
        return 1
    end

    # Without a search, always show the list; with one, connect straight away
    # when it matches a single item
    set -l fzf_options --delimiter \t --with-nth 1,2 --exit-0 --prompt 'db> '
    if test (count $argv) -gt 0
        set -a fzf_options --select-1 --query "$argv"
    end

    set -l choice (printf '%s\n' $items | sort -f | fzf $fzf_options)
    or return 1

    set -l fields (string split \t -- $choice)
    set -l account $fields[3]
    set -l id $fields[4]

    # One line per field, in this order; a missing field gives an empty line
    set -l details (op item get $id --account $account --format json |
        jq -r '.fields as $fields
            | ("database_type", "hostname", "port", "database", "username", "password") as $id
            | (first($fields[] | select(.id == $id) | .value) // "")')
    or return 1

    set -l type $details[1]
    set -l host $details[2]
    set -l port $details[3]
    set -l database $details[4]
    set -l user $details[5]
    set -l password $details[6]

    set -l args
    switch $type
        case postgresql
            test -n "$host"; and set -a args --host $host
            test -n "$port"; and set -a args --port $port
            test -n "$user"; and set -a args --username $user
            test -n "$database"; and set -a args --dbname $database

            # command: skip any `op plugin run` alias for pgcli
            PGPASSWORD=$password command pgcli $args
        case mysql
            # mycli has no password variable, but reads a whole DSN from
            # MYSQL_DSN and URL-decodes it. fish's url escape leaves / alone,
            # which would end the host part early, so encode it too
            set -l dsn mysql://
            if test -n "$user"
                set dsn $dsn(string escape --style=url -- $user | string replace -a / %2F)
                if test -n "$password"
                    set dsn $dsn:(string escape --style=url -- $password | string replace -a / %2F)
                end
                set dsn $dsn@
            end
            set dsn $dsn$host
            test -n "$port"; and set dsn $dsn:$port
            test -n "$database"; and set dsn $dsn/(string escape --style=url -- $database | string replace -a / %2F)

            MYSQL_DSN=$dsn command mycli
        case '*'
            echo "db: \"$fields[1]\" has database type \"$type\"; only postgresql and mysql are supported" >&2
            return 1
    end
end
