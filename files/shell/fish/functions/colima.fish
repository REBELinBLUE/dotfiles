# FIXME: Workaround for XDG_CONFIG_HOME being set but brew service not respecting it
function colima --wraps=colima
    command env -u XDG_CONFIG_HOME colima $argv
end
