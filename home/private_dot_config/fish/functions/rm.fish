function rm --wraps=rm
    # Only prompt when a person is at the shell; scripts and tools that run
    # commands through fish would otherwise get a prompt they can't answer
    if status is-interactive
        command rm -i $argv
    else
        command rm $argv
    end
end
