function phpunit -d "Runs PHPUnit with a desktop notification"
    set -l bin vendor/bin/phpunit
    test -x $bin; or set bin (command -s phpunit)
    if test -z "$bin"
        echo "phpunit: not found" >&2
        return 127
    end

    php $bin $argv
    set -l rc $status

    set -l icons $HOME/.local/share/chezmoi/misc/icons
    switch $rc
        case 0
            set -f subtitle Success; set -f message "Tests ran successfully"
            set -f image $icons/Success.icns; set -f sound Glass
        case 1 2
            set -f subtitle Failed; set -f message "Tests are broken"
            set -f image $icons/Failed.icns; set -f sound Basso
        case '*'
            set -f subtitle Error; set -f message "PHPUnit exited with $rc"
            set -f image $icons/Failed.icns; set -f sound Basso
    end

    if command -q terminal-notifier
        terminal-notifier -activate com.googlecode.iTerm2 \
            -contentImage $image -title PHPUnit -subtitle $subtitle \
            -sound $sound -message $message >/dev/null
    end

    return $rc
end
