function ps -d "ps with colorized output" --wraps=ps
    _colorize ps $argv
end
