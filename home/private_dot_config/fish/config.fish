# Exports and abbreviations load from conf.d (00-exports.fish, abbr.fish) before this file

set -g fish_greeting

if status is-interactive
    if type -q starship
        # Transient prompt: once a command runs, its prompt collapses to the
        # prompt character
        function starship_transient_prompt_func
            starship module character $argv
        end

        # function starship_transient_rprompt_func
        #     starship prompt --profile transient_right $argv
        # end

        starship init fish | source

        if test "$TERM_PROGRAM" = vscode
            # VS Code's shell integration wraps fish_prompt without passing on
            # its arguments, so fish's --final-rendering never reaches Starship.
            # Use Starship's older method there: Enter sets $TRANSIENT, which
            # Starship's prompt reads directly
            bind --user \r __starship_transient_execute
            bind --user -M insert \r __starship_transient_execute
        else
            enable_transience
        end
    end

    # if type -q gpgconf
    #     gpgconf --launch gpg-agent
    # end

    if test -e $HOME/.config/op/plugins.sh
        source $HOME/.config/op/plugins.sh
    end

    if test -e $HOME/.iterm2_shell_integration.fish
        source $HOME/.iterm2_shell_integration.fish
    end
end

# Load any additional scripts
if test -e $HOME/.config/extras.fish
    source $HOME/.config/extras.fish
end
