function ping -d "Ping with colorized output" --wraps=ping
    _colorize ping $argv
end
