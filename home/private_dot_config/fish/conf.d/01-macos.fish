
# Homebrew options from brew shellenv
set -xg HOMEBREW_PREFIX "/opt/homebrew"
set -xg HOMEBREW_CELLAR "$HOMEBREW_PREFIX/Cellar"
set -xg HOMEBREW_REPOSITORY "$HOMEBREW_PREFIX"

# Set the session ssh-agent socket path
# https://www.1password.dev/ssh/agent/compatibility#agent-configuration-with-ssh_auth_sock
if test -e "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    set -xg SSH_AUTH_SOCK "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
end

if test -e "$HOMEBREW_PREFIX/opt/openjdk@21"
    set -xg JAVA_HOME $HOMEBREW_PREFIX/opt/openjdk@21
end

set -xg GOPATH $HOME/.go

# FIXME: Is this used?
set -xg nvm_prefix $HOMEBREW_PREFIX/opt/nvm

# fish_add_path skips dirs that don't exist or are already in PATH, so nested
# shells don't duplicate entries. --global --path edits PATH directly instead of
# the universal fish_user_paths.
fish_add_path --global --path --append \
            /usr/local/MacGPG2/bin \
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
        $HOMEBREW_PREFIX/opt/grep/libexec/gnubin \
        $HOMEBREW_PREFIX/opt/mysql-client@8.4/bin \
        $HOMEBREW_PREFIX/opt/postgresql@16/bin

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