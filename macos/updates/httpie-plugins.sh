#!/usr/bin/env bash

set -uo pipefail

httpie cli plugins list | grep -E '^\w+-' | awk '{print $1}' | xargs -I {} httpie cli plugins upgrade {}