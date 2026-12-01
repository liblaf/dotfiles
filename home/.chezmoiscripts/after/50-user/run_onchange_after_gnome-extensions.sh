#!/bin/bash
# -*- mode: sh; -*-
set -o errexit
set -o nounset
set -o pipefail

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

readonly extensions_to_install=(
  codex-meter@slobbe.github.io
  display-brightness-ddcutil@themightydeity.github.com
  lockkeys@vaina.lt
)
gext install "${extensions_to_install[@]}"

readonly extensions_to_enable=(
  # /system
  appindicatorsupport@rgcjonas.gmail.com
  BingWallpaper@ineffable-gmail.com
  copyous@boerdereinar.dev
  dash-to-dock@micxgx.gmail.com
  drive-menu@gnome-shell-extensions.gcampax.github.com
  screenshot-window-sizer@gnome-shell-extensions.gcampax.github.com
  Vitals@CoreCoding.com
  # /user
  "${extensions_to_install[@]}"
)
gext enable "${extensions_to_enable[@]}"
