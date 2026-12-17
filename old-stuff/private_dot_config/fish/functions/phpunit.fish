function phpunit -d "Runs PHPUnit" --wraps=phpunit
    php (which phpunit) "$argv"

    if [ $status -eq 0 ]
        set TITLE "Success"
        set MESSAGE "Tests ran succesfully"
        set IMAGE "$HOME/.local/share/chezmoi/old-stuff/icons/Success.icns"
        set SOUND "Glass"
    else if [ $status -eq 1 ]; or [ $status -eq 2 ]
        set TITLE "Failed"
        set MESSAGE "Tests are broken"
        set IMAGE "$HOME/.local/share/chezmoi/old-stuff/icons/Failed.icns"
        set SOUND "Basso"
    else
        return $status
    end

    set -l PREFIX (brew --prefix terminal-notifier)

    eval $PREFIX/bin/terminal-notifier -activate "com.googlecode.iTerm2" \
                                       -contentImage "$IMAGE" \
                                       -title "PHPUnit" \
                                       -subtitle "$TITLE" \
                                       -sound "$SOUND" \
                                       -message "$MESSAGE"
end
