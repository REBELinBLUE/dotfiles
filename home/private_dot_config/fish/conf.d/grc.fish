# Interactive only
status is-interactive; or return

# Colourise command output with grc (brew 'grc')
# -es colours stdout and stderr; --colour=auto turns off when piped

for cmd in df diff dig gcc netstat ping ps traceroute
    function $cmd --inherit-variable cmd --wraps=$cmd
        if type -q grc
            grc -es --colour=auto $cmd $argv
        else
            command $cmd $argv
        end
    end
end
