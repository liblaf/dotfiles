#!/bin/bash
set -o errexit -o nounset -o pipefail

read -r -s -p "[keyring] password for $USER: " password
echo >&2
printf '%s' "$password" |
  systemd-run --scope --quiet --collect --user -- \
    env --unset='XDG_SESSION_ID' \
    gnome-keyring-daemon --daemonize --replace --unlock
locked="$(
  retry --times='3' -- \
    busctl --auto-start='no' --user get-property \
    org.freedesktop.secrets \
    /org/freedesktop/secrets/aliases/default \
    org.freedesktop.Secret.Collection \
    Locked
)"
if [[ $locked != 'b false' ]]; then
  printf 'unlock-keyring.sh: failed to unlock default keyring (Locked=%s)\n' "$locked" >&2
  exit 1
fi
systemctl --user try-restart gnome-remote-desktop.service
