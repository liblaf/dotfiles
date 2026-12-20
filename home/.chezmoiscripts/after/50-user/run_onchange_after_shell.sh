#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

shell="$(
  getent passwd "$USER" |
    cut --delimiter ':' --fields 7
)"
if [[ $shell != /usr/bin/fish ]]; then
  chsh --shell /usr/bin/fish
fi
