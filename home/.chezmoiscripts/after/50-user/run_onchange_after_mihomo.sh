#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

sudo systemctl --now enable mihomo.service
systemctl --user --now enable mihomo-update.timer
systemctl --user --now disable sub-store-publish.timer
