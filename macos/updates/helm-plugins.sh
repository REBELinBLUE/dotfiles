#!/usr/bin/env bash

set -uo pipefail

helm plugin list | tail -n +2 | awk '{print $1}' | xargs -I {} helm plugin update {}