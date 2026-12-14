function dir --wraps=ls
    command dir --classify=auto --color=auto --quoting-style=literal $argv
end
