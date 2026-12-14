function ls --wraps=ls
    command ls --classify=auto --color=auto --quoting-style=literal $argv
end
