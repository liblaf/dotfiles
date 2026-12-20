#!/bin/bash

function append-path() {
  case ":$PATH:" in
    *:"$1":*) ;;
    *) PATH="${PATH:+$PATH:}$1" ;;
  esac
}

function docker() {
  if id --groups --name | grep --word-regexp --quiet 'docker'; then
    command docker "$@"
  else
    newgrp docker -c "docker $*"
  fi
}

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

function has-nvidia() {
  # ref: <https://github.com/CachyOS/chwd/blob/master/profiles/pci/graphic_drivers/profiles.toml>
  lspci -n -d '10de::' |
    awk '
      $2 ~ /^(0300|0302|0380):/ { found = 1 }
      END {
        if (found) {
          exit 0
        } else {
          exit 1
        }
      }
    '
}

function service-user-add() {
  local -r login="$1"
  local -r uid="$2"
  local -r comment="$3"

  if ! getent group 'srv' &> /dev/null; then
    sudo groupadd --gid '33565' --users "$USER" 'srv'
  fi
  if ! getent passwd "$login" &> /dev/null; then
    sudo useradd --comment "$comment" --groups 'srv' --no-create-home \
      --no-user-group --shell '/usr/bin/nologin' --uid "$uid" "$login"
  fi
}
