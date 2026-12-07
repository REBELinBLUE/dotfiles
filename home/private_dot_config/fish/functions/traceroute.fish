function traceroute -d "traceroute with colorized output" --wraps=traceroute
    _colorize traceroute $argv
end
