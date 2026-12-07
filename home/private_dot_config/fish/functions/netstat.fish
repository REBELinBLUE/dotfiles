function netstat -d "netstat with colorized output" --wraps=netstat
    _colorize netstat $argv
end
