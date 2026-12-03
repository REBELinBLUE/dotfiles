function df -d "df with colorized output" --wraps=df
    _colorize --config=conf.df df $argv
end
