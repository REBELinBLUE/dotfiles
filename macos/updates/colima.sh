#!/usr/bin/env bash

set -uo pipefail

colima status >/dev/null 2>&1 && colima update || true