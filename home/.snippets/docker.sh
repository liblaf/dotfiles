#!/bin/bash

function docker() {
  if id --groups --name | grep --word-regexp --quiet 'docker'; then
    command docker "$@"
  else
    newgrp docker -c "docker $*"
  fi
}
