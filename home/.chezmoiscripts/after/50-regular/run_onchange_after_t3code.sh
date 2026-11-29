#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

if [[ ":$PATH:" != *":$HOME/.bun/bin:"* ]]; then
  export PATH="$HOME/.bun/bin:$PATH"
fi

load_state="$(systemctl --property=LoadState --value --user show t3code.service)"
if [[ $load_state != "loaded" ]]; then
  t3 up --lan
fi
