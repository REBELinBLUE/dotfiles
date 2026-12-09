# Used with direnv to set environment variables for 1password and AWS Vault
function aws --wraps=aws
    if not set -q AWS_VAULT
        if type -q aws-vault; and set -q AWS_VAULT_PROFILE
            aws-vault exec $AWS_VAULT_PROFILE -- aws $argv
            return
        end

        if type -q op; and test -e ~/.config/op/plugins/used_items/aws.json
            op plugin run -- aws $argv
            return
        end
    end

    command aws $argv
end
