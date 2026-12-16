# Prefer UK English and use UTF-8. macOS always has this locale.
set -xg LANG "en_GB.UTF-8"
set -xg LC_CTYPE "en_GB.UTF-8"
set -xg LC_MESSAGES "en_GB.UTF-8"

# Make code the default editor locally and nano when via SSH
if not set -q SSH_CLIENT; and not set -q SSH_TTY
    set -xg EDITOR "code -w"
else
    set -xg EDITOR "nano -w"
end

# Set the session ssh-agent socket path
# https://www.1password.dev/ssh/agent/compatibility#agent-configuration-with-ssh_auth_sock
# if test -e "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
#     set -xg SSH_AUTH_SOCK "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
# end

# Homebrew options from brew shellenv
set -xg HOMEBREW_PREFIX "/opt/homebrew"
set -xg HOMEBREW_CELLAR "$HOMEBREW_PREFIX/Cellar"
set -xg HOMEBREW_REPOSITORY "$HOMEBREW_PREFIX"

if test -n "$MANPATH" 
    set -xg MANPATH (string replace --regex '^:*(.*?):*$' ':$1' -- "$MANPATH")
end

if not set --query INFOPATH;
    set INFOPATH ''
end

set -xg INFOPATH "$HOMEBREW_PREFIX/share/info" $INFOPATH

set HOMEBREW_COMMAND_NOT_FOUND_HANDLER $HOMEBREW_PREFIX/Library/Homebrew/command-not-found/handler.fish
if test -f $HOMEBREW_COMMAND_NOT_FOUND_HANDLER
    source $HOMEBREW_COMMAND_NOT_FOUND_HANDLER
end

if test -e "$HOMEBREW_PREFIX/opt/openjdk@21"
    set -xg JAVA_HOME $HOMEBREW_PREFIX/opt/openjdk@21
end

set -xg GOPATH $HOME/.go

# FIXME: Is this used?
# maybe something to do with this https://github.com/derekstavis/plugin-nvm/pull/22
# variable seems to be used in fisher nvm
set -xg nvm_prefix $HOMEBREW_PREFIX/opt/nvm

# fish_add_path skips dirs that don't exist or are already in PATH, so nested
# shells don't duplicate entries. --global --path edits PATH directly instead of
# the universal fish_user_paths.
fish_add_path --global --path --append \
            /usr/local/MacGPG2/bin
            # FIXME: Do we need this along with the cli version?

fish_add_path --global --path --append \
            $HOME/.local/bin \
            $HOME/.nvm/default/bin \
            $HOME/.krew/bin \
            $HOME/.composer/vendor/bin
            # Not actually used right now
            # $GOPATH/bin 
            # $HOME/.cargo/bin \
            # $HOME/Library/Python/*/bin

# --move keeps this block at the front even if a parent process already put
# some of these dirs further down PATH.
fish_add_path --global --path --move \
        $HOMEBREW_PREFIX/opt/vim/bin \
        $HOMEBREW_PREFIX/opt/nano/bin \
        $HOMEBREW_PREFIX/opt/sqlite/bin \
        $HOMEBREW_PREFIX/bin \
        $HOMEBREW_PREFIX/sbin \
        $HOMEBREW_PREFIX/opt/gnu-sed/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/findutils/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/gnu-indent/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/gnu-tar/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/gnu-which/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/make/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/gnu-getopt/bin \
        $HOMEBREW_PREFIX/opt/grep/libexec/gnubin

# MANPATH is deliberately left unset. When it is unset, macOS man (/usr/bin/man,
# search_path) builds the search path from PATH: for each entry it uses
# <dir>/man if that exists, otherwise for */bin dirs ../share/man and ../man
# (so /usr/bin gives /usr/share/man). Homebrew puts a man/ link inside each
# libexec/gnubin, so the GNU pages win in the same order as the GNU commands,
# and anything added to PATH brings its man pages with it. Uncomment only if a
# page can't be found that way.
#set -xg MANPATH $HOMEBREW_PREFIX/opt/findutils/libexec/gnuman \
#                $HOMEBREW_PREFIX/opt/coreutils/share/man \
#                $HOMEBREW_PREFIX/opt/gnu-tar/libexec/gnuman \
#                $HOMEBREW_PREFIX/opt/gnu-which/libexec/gnuman \
#                $HOMEBREW_PREFIX/opt/gnu-sed/libexec/gnuman \
#                $HOMEBREW_PREFIX/opt/make/libexec/gnuman \
#                $HOMEBREW_PREFIX/opt/mysql-client@8.4/share/man \
#                $HOMEBREW_PREFIX/opt/postgresql@16/share/man \
#                $HOMEBREW_PREFIX/share/man \
#                /usr/local/MacGPG2/share/man \
#                "" # Trailing ':' makes man also search its default dirs

# Turn off noise from terragrunt
set -xg TG_LOG_FORMAT bare

# Default log level for NPM
set -xg NPM_CONFIG_LOGLEVEL "error"

# Reuse the Composer GitHub OAuth token
# This is needed on work machine but not personal machine
# FIXME and what about HOMEBREW_GITHUB_API_TOKEN
# if test -e ~/.composer/auth.json; and type -q jq
#     set -l token (jq -r '."github-oauth"."github.com" // empty' < ~/.composer/auth.json)
#     if test -n "$token"
#         set -gx GITHUB_TOKEN $token
#     end
# end

# Fix behat colours
# set -xg BEHAT_PARAMS '{"formatters": {"pretty": {"output_styles": {"comment": ["blue"]}}}}'
