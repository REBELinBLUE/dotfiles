function topgrade --wraps=topgrade
    switch "$argv[1]"
        case --cluster
            command topgrade --only remotes --remote-host-limit="^(master|node-[1-3])\$" $argv[2..-1]
        case --servers
            command topgrade --only remotes --remote-host-limit="^(controller|linode)\$" $argv[2..-1]
        case '*'
            command topgrade $argv
    end
end
