#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail

function install-arch() {
  mkdir --parents --verbose -- "$MOUNTPOINT/iso/"
  pushd "$MOUNTPOINT/iso/"
  xhs --check-status --follow --ignore-stdin \
    GET 'https://mirrors.cernet.edu.cn/archlinux/iso/latest/sha256sums.txt' |
    awk '$2 == "archlinux-x86_64.iso"' > 'archlinux-x86_64.iso.sha256'
  _download 'archlinux-x86_64.iso' \
    'https://mirrors.cernet.edu.cn/archlinux/iso/latest/archlinux-x86_64.iso'
  popd
}

function install-cachyos() {
  mkdir --parents --verbose -- "$MOUNTPOINT/iso/"
  pushd "$MOUNTPOINT/iso/"
  local -r version="$(
    xhs --check-status --follow --ignore-stdin GET 'https://cachyos.org/versions.json' |
      yq eval '.desktopISOVersion' --exit-status --unwrapScalar
  )"
  xhs --output="cachyos-desktop-linux-$version.iso.sha256" \
    --download --check-status --follow --ignore-stdin \
    GET "https://cernet.mirrors.ustc.edu.cn/cachyos/ISO/desktop/$version/cachyos-desktop-linux-$version.iso.sha256"
  _download "cachyos-desktop-linux-$version.iso" \
    "https://cernet.mirrors.ustc.edu.cn/cachyos/ISO/desktop/$version/cachyos-desktop-linux-$version.iso"
  popd
}

function install-mihomo() {
  mkdir --parents --verbose -- "$MOUNTPOINT/mihomo/"
  cp --dereference --recursive --no-target-directory --verbose '/etc/mihomo/' "$MOUNTPOINT/mihomo/"
  install --verbose "$(type -P mihomo)" "$MOUNTPOINT/mihomo/mihomo"
}

function install-windows() {
  mkdir --parents --verbose -- "$MOUNTPOINT/iso/"
  pushd "$MOUNTPOINT/iso/"
  local -r sha256="$(
    xhs --check-status --follow --ignore-stdin GET 'https://www.microsoft.com/en-us/software-download/windows11' |
      xq --no-pager --query 'td:matches(English 64-bit) + td' --strict
  )"
  local -r id="$(
    xhs --check-status --follow --ignore-stdin GET 'https://msdl.tech-latest.com/data/products.json' |
      yq eval '
        to_entries[]
        | select(
            .value.name != "*China*"
            and .value.badge == "LATEST"
            and (.value.archs | contains(["x64"]))
          )
        | .key
      ' --exit-status --unwrapScalar
  )"
  local url=''
  local tries=0
  until [[ -n $url ]]; do
    if ((++tries > 3)); then
      return 1
    fi
    url="$(: | MSDL_NO_TELEMETRY=1 MSDL_NO_CONTRIBUTE=1 msdl --id "$id" --lang 'English')" || true
  done
  local -r filename="$(
    python - "$url" << 'PY'
import sys
from posixpath import basename
from urllib.parse import urlsplit

print(basename(urlsplit(sys.argv[1]).path))
PY
  )"
  printf '%s  %s\n' "$sha256" "$filename" > "$filename.sha256"
  _download "$filename" "$url"
  popd
}

function main() {
  local -r MOUNTPOINT="${1:-"/run/media/$USER/Ventoy"}"
  if (("$#" == 0)) && ! mountpoint --quiet "$MOUNTPOINT"; then
    udisksctl mount --block-device '/dev/disk/by-label/Ventoy'
  fi
  mountpoint "$MOUNTPOINT"
  export MOUNTPOINT
  for name in arch cachyos mihomo windows; do
    if [[ ",${SKIP:-}," != *",$name,"* ]]; then
      "install-$name"
    fi
  done
}

function _download() {
  local -r output="$1"
  local -r url="$2"
  local tries=0
  until sha256sum --check --strict "$output.sha256"; do
    if ((++tries > 3)); then
      return 1
    fi
    xhs --output="$output.download" --download --check-status --follow --ignore-stdin GET "$url"
    mv --verbose "$output.download" "$output"
  done
}

main "$@"
