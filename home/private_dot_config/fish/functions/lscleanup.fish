function lscleanup -d 'Rebuild the Launch Services database (fixes duplicate "Open With" entries)'
    set -l lsregister /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

    command $lsregister -gc
    command $lsregister -r -f -all local,system,user
    command killall Finder
end
