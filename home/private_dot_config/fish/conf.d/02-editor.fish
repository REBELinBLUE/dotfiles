# Make code the default editor locally and nano when via SSH
if not set -q SSH_CLIENT; and not set -q SSH_TTY
    set -xg EDITOR "code -w"
else
    set -xg EDITOR "nano -w"
end
