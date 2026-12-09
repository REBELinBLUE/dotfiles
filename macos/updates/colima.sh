#!/usr/bin/env bash
# Install the latest Node LTS via nvm when a newer one is released,
# carrying global npm packages over from the previous LTS.

set -uo pipefail

colima status >/dev/null 2>&1 && colima update || true