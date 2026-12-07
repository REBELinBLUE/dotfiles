#!/usr/bin/env bash

source $HOME/.dotfiles/scripts/utils/utils.sh

# Symlink sublime settings files
if is_os "darwin"; then
    for path in ${HOME}/.dotfiles/files/sublimetext/*.sublime-settings; do
        if [ -f "${path}" ]; then
            name=$(basename "${path}")

            if [ -f "${HOME}/Library/Application Support/Sublime Text/Packages/User/${name}" ]; then
                rm "${HOME}/Library/Application Support/Sublime Text/Packages/User/${name}"
            fi

            ln -s "${path}" "${HOME}/Library/Application Support/Sublime Text/Packages/User/${name}"
        fi
    done
fi

# Symlink any files except those listed above
for path in $HOME/.dotfiles/files/.*; do
    if [ -f $path ]; then
        name=$(basename $path)

        if [ -f $HOME/$name ]; then
            rm $HOME/$name
        fi

        ln -s $path $HOME/$name
    fi
done

# Make ~/.config directory if missing
if [ ! -d $HOME/.config ]; then
    mkdir $HOME/.config
fi

# Make ~/.local directory if missing
if [ ! -d $HOME/.local ]; then
    mkdir -p $HOME/.local/share/
fi

# Symlink inputrc
if [ ! -d $HOME/.config/readline/ ]; then
    mkdir -p $HOME/.config/readline/
fi

if [ ! -e $HOME/Library/Application\ Support/com.mitchellh.ghostty/config.ghostty ]; then
    ln -s $HOME/.dotfiles/files/config/config.ghostty $HOME/Library/Application\ Support/com.mitchellh.ghostty/config.ghostty
fi

# Symlink gnupg
if [ ! -f $HOME/.gnupg/gpg-agent.conf ]; then
    ln -s $HOME/.dotfiles/files/config/gpg-agent.conf $HOME/.gnupg/gpg-agent.conf
fi

if [ ! -f $HOME/.gnupg/gpg.conf ]; then
    ln -s $HOME/.dotfiles/files/config/gpg.conf $HOME/.gnupg/gpg.conf
fi

if [ ! -f $HOME/.gnupg/scdaemon.conf ]; then
    ln -s $HOME/.dotfiles/files/config/scdaemon.conf $HOME/.gnupg/scdaemon.conf
fi

/usr/local/MacGPG2/bin/gpgconf --kill all

if [ ! -f $HOME/.config/extras.fish ]; then
    echo -e "#!/usr/bin/env fish\n\n# Stick any extra functions and exports for fish in this file" > $HOME/.config/extras.fish
    echo "set -gx HOMEBREW_GITHUB_API_TOKEN your_token_here" >> $HOME/.config/extras.fish
    $EDITOR $HOME/.config/extras.fish
fi
