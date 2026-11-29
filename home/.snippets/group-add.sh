#!/bin/bash

function group-add() {
  local group="$1"
  local user="${2:-"$USER"}"
  if getent group "$group" &> /dev/null; then
    # ref: <https://wiki.archlinux.org/title/Users_and_groups#Group_management>
    sudo gpasswd --add "$user" "$group"
  else
    echo "group '$group' does not exist" >&2
    return 1
  fi
}
