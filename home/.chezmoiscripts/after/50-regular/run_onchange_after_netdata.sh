#!/bin/bash
# -*- mode: sh; -*-
set -o errexit
set -o nounset
set -o pipefail

if systemd-detect-virt --quiet; then exit; fi

readonly files=(
  /etc/netdata/claim.conf
  /etc/netdata/health_alarm_notify.conf
)
sudo chown --verbose root:netdata "${files[@]}"
sudo chmod --verbose 'u=rw,g=r,o=' "${files[@]}"

sudo systemctl --now enable netdata.service
sudo netdatacli reload-claiming-state
