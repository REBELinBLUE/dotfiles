function cp --wraps=cp
    # Only prompt/report when a person is at the shell; scripts and tools that
    # run commands through fish would otherwise get a prompt they can't answer
    if status is-interactive
        command cp -iv $argv
    else
        command cp $argv
    end
end
