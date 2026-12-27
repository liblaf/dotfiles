#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

# ref: <https://github.com/CachyOS/CachyOS-PKGBUILDS/blob/master/cachyos-rate-mirrors/cachyos-rate-mirrors>

function country() {
  curl --silent 'https://geoip.kde.org/v1/ubiquity' |
    sed --quiet 's|.*<CountryCode>\(.*\)</CountryCode>.*|\1|p'
}

readonly repo="$1"

case "$repo" in
  'arch')
    if [[ "$(country)" == "CN" ]]; then
      export RATE_MIRRORS_COMPLETION='0.8'
      export RATE_MIRRORS_COUNTRY_NEIGHBORS_PER_COUNTRY='0'
      export RATE_MIRRORS_COUNTRY_TEST_MIRRORS_PER_COUNTRY='50'
      export RATE_MIRRORS_INCLUDE_COUNTRIES='CN'
    fi
    ;;
  'arch4edu')
    export RATE_MIRRORS_MIRROR_LIST_FILE='https://cdn.jsdelivr.net/gh/arch4edu/mirrorlist/mirrorlist.arch4edu'
    ;;
  'archlinuxcn')
    export RATE_MIRRORS_MIRROR_LIST_FILE='https://cdn.jsdelivr.net/gh/archlinuxcn/mirrorlist-repo/archlinuxcn-mirrorlist'
    ;;
esac

RATE_MIRRORS_SAVE="$(mktemp)"
export RATE_MIRRORS_SAVE
export RATE_MIRRORS_ALLOW_ROOT=true
direct.sh rate-mirrors "$repo"

case "$repo" in
  'arch') readonly mirrorlist='/etc/pacman.d/mirrorlist' ;;
  'chaotic-aur') readonly mirrorlist='/etc/pacman.d/chaotic-mirrorlist' ;;
  *) readonly mirrorlist="/etc/pacman.d/$repo-mirrorlist" ;;
esac
sudo install --backup='simple' --mode='u=rw,go=r' --suffix='-backup' \
  --verbose "$RATE_MIRRORS_SAVE" "$mirrorlist"

case "$repo" in
  'cachyos')
    tmpfile_v3="$(mktemp)"
    # shellcheck disable=SC2016
    sed 's|/$arch/|/$arch_v3/|g' "$RATE_MIRRORS_SAVE" > "$tmpfile_v3"
    sudo install --backup='simple' --mode='u=rw,go=r' --suffix='-backup' --verbose \
      "$tmpfile_v3" '/etc/pacman.d/cachyos-v3-mirrorlist'
    rm --force "$tmpfile_v3"
    tmpfile_v4="$(mktemp)"
    # shellcheck disable=SC2016
    sed 's|/$arch/|/$arch_v4/|g' "$RATE_MIRRORS_SAVE" > "$tmpfile_v4"
    sudo install --backup='simple' --mode='u=rw,go=r' --suffix='-backup' --verbose \
      "$tmpfile_v4" '/etc/pacman.d/cachyos-v4-mirrorlist'
    rm --force "$tmpfile_v4"
    ;;
esac

rm --force "$RATE_MIRRORS_SAVE"
