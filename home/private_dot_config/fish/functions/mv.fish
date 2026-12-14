function mv --wraps=mv
    # Only prompt/report when a person is at the shell; scripts and tools that
    # run commands through fish would otherwise get a prompt they can't answer
    if status is-interactive
        command mv -iv $argv
    else
        command mv $argv
    end
end
