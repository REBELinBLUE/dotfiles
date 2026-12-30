# Completions for the topgrade function (~/.config/fish/functions/topgrade.fish)
# This file shadows topgrade's own completions (same name, earlier in $fish_complete_path),
# so load those first, then add the custom flags
command -q topgrade; and topgrade --gen-completion fish 2>/dev/null | source

# Only handled by the function when given as the first argument
set -l __topgrade_first "test (count (commandline -opc)) -eq 1"

complete -c topgrade -n $__topgrade_first -l cluster -d 'Upgrade the cluster nodes (master, node-1..3)'
complete -c topgrade -n $__topgrade_first -l servers -d 'Upgrade the servers (controller, linode)'
