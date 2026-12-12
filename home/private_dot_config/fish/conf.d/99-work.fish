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
