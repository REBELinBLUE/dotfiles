# Colourise command output with grc (brew 'grc')
# -es colours stdout and stderr; --colour=auto turns off when piped
# conf.d runs before config.fish sets PATH, so check for grc at call time, not here

if status is-interactive
    for cmd in df diff dig gcc head netstat ping ps tail traceroute
        function $cmd --inherit-variable cmd --wraps=$cmd
            if type -q grc
                grc -es --colour=auto $cmd $argv
            else
                command $cmd $argv
            end
        end
    end
end
