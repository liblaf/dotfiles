#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

if [[ ":$PATH:" != *":$HOME/.bun/bin:"* ]]; then
  export PATH="$HOME/.bun/bin:$PATH"
fi

skills add 'https://skills.sh/p/bPQg22BUoTYVwGXy' --global \
  --agent 'antigravity-cli' \
  --agent 'claude-code' \
  --agent 'codex' \
  --agent 'opencode' \
  --yes
