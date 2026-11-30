#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

read -r -p 'login: ' login
read -r -p 'comment: ' comment
read -r -p 'public key: ' public_key

ssh-keygen -l -f - <<< "$public_key"
sudo useradd --comment "$comment" --create-home --shell '/bin/bash' --user-group -- "$login"
sudo passwd -- "$login"
home="$(getent passwd "$login" | cut --delimiter=':' --fields=6)"
sudo install --group="$login" --mode='u=rwx,go=' --owner="$login" --verbose --directory -- "$home/.ssh"
sudo install --backup --group="$login" --mode='u=rw,go=' --owner="$login" --verbose -- /dev/stdin "$home/.ssh/authorized_keys" <<< "$public_key"
