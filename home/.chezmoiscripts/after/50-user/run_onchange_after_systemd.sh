#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

sudo systemctl --now enable bluetooth.service
sudo systemctl --now enable earlyoom.service
sudo systemctl --now enable logrotate.timer
systemctl --user --now enable journalctl-desktop-notification.service
systemctl --user --now enable pueued.service
