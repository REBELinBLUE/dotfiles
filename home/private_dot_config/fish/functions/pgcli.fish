function pgcli --description 'pgcli; with no arguments, pick a PostgreSQL connection from 1Password'
    # With arguments, runs pgcli unchanged. Without, picks a PostgreSQL
    # Database item from 1Password (see __op_database) and connects to it.
    # The password goes in PGPASSWORD, never on the command line or on disk.
    if test (count $argv) -gt 0
        command pgcli $argv
        return
    end

    set -l details (__op_database postgresql)
    or return

    set -l args
    test -n "$details[1]"; and set -a args --host $details[1]
    test -n "$details[2]"; and set -a args --port $details[2]
    test -n "$details[4]"; and set -a args --username $details[4]
    test -n "$details[3]"; and set -a args --dbname $details[3]

    PGPASSWORD=$details[5] command pgcli $args
end
