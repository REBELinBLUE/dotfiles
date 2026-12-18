function mycli --description 'mycli; with no arguments, pick a MySQL connection from 1Password'
    # With arguments, runs mycli unchanged. Without, picks a MySQL Database
    # item from 1Password (see __op_database) and connects to it.
    #
    # mycli has no password variable, but reads a whole DSN from MYSQL_DSN and
    # URL-decodes it, so the password never appears on the command line or on
    # disk. fish's url escape leaves / alone, which would end the host part
    # early, so that is encoded too.
    if test (count $argv) -gt 0
        command mycli $argv
        return
    end

    set -l details (__op_database mysql)
    or return

    set -l host $details[1]
    set -l port $details[2]
    set -l database $details[3]
    set -l user $details[4]
    set -l password $details[5]

    set -l dsn mysql://
    if test -n "$user"
        set dsn $dsn(string escape --style=url -- $user | string replace -a / %2F)
        if test -n "$password"
            # PyMySQL (mycli's driver) turns the password into bytes as
            # Latin-1, but MySQL expects UTF-8 bytes (as the mysql client
            # sends), so a password with e.g. £ is rejected. Re-encode it so
            # PyMySQL's Latin-1 step yields the UTF-8 bytes; ASCII is unchanged
            set -l latin1 (printf '%s' $password | iconv -f latin1 -t utf-8 | string collect)
            set dsn $dsn:(string escape --style=url -- $latin1 | string replace -a / %2F)
        end
        set dsn $dsn@
    end
    set dsn $dsn$host
    test -n "$port"; and set dsn $dsn:$port
    test -n "$database"; and set dsn $dsn/(string escape --style=url -- $database | string replace -a / %2F)

    MYSQL_DSN=$dsn command mycli
end
