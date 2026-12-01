#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

if [[ -n "$(resticprofile --quiet status)" ]]; then exit; fi

# TODO: restore from backup interactively
