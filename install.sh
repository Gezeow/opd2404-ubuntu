#!/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
mode=${1:-check}
host() {
  [[ $(uname -m) == aarch64 ]] || { echo 'Requires arm64.' >&2; return 1; }
  [[ $(tr -d '\0' </proc/device-tree/model) == 'Oneplus Pad Pro' ]] || { echo 'Not the tested OnePlus Pad Pro.' >&2; return 1; }
  . /etc/os-release
  [[ $ID == ubuntu && $VERSION_ID == 26.04 ]] || { echo 'Requires Ubuntu 26.04.' >&2; return 1; }
}
put() {
  local src=$1 dst=$2 mode=$3
  if [[ -e $dst || -L $dst ]]; then
    [[ ! -L $dst && -f $dst ]] && cmp -s -- "$src" "$dst" && return 0
    printf 'Existing file differs, not replaced: %s\n' "$dst" >&2
    return 1
  fi
  install -D -m "$mode" -- "$src" "$dst"
}
case "$mode" in
check)
  host
  printf 'Kernel: %s\n' "$(uname -r)"
  cat /sys/power/mem_sleep 2>/dev/null || :
  for m in nt36532e_ts qcom_iris sc8547_cp; do modinfo -F filename "$m" 2>/dev/null || printf '%s: unavailable\n' "$m"; done
  ;;
system)
  host
  [[ ${EUID} == 0 ]] || { echo 'Run system mode with sudo.' >&2; exit 1; }
  [[ -f /usr/lib/firmware/novatek/DT-novatek-nt36532.bin ]] || { echo 'Import the touch firmware first. See docs/firmware.md.' >&2; exit 1; }
  modinfo nt36532e_ts >/dev/null
  put "$here/overlay/90-opd2404-lid.conf" /etc/systemd/logind.conf.d/90-opd2404-lid.conf 0644
  put "$here/overlay/90-opd2404-touch.conf" /etc/modules-load.d/90-opd2404-touch.conf 0644
  apt-get install --no-install-recommends ibus-libpinyin ibus-rime ibus-gtk3 librime-bin alsa-ucm-conf libavcodec62
  echo 'System packages and drop-ins checked. No automatic reboot, suspend, module unload, or partition changes.'
  ;;
desktop)
  host
  [[ ${EUID} != 0 ]] || { echo 'Run desktop mode as the desktop user.' >&2; exit 1; }
  b="$HOME/.local/bin"; a="$HOME/.local/share/applications"; x="$HOME/.local/share/gnome-shell/extensions/opd-pogo-osk@local"
  put "$here/overlay/extension.js" "$x/extension.js" 0644
  put "$here/overlay/metadata.json" "$x/metadata.json" 0644
  put "$here/scripts/firefox-hardware" "$b/opd-firefox-hardware" 0700
  put "$here/scripts/chatgpt-wayland" "$b/opd-chatgpt-wayland" 0700
  put "$here/scripts/suspend-check.sh" "$b/opd-suspend-check" 0700
  temp=$(mktemp); trap 'rm -f -- "$temp"' EXIT
  entry() {
    printf '[Desktop Entry]\nType=Application\nName=%s\nExec="%s"\nTryExec=%s\nIcon=%s\nTerminal=false\nCategories=Network;\n' "$1" "$2" "$2" "$3" >"$temp"
    put "$temp" "$a/$4.desktop" 0644
  }
  entry 'Firefox 硬解' "$b/opd-firefox-hardware" firefox opd-firefox-hardware
  entry 'ChatGPT 原生显示' "$b/opd-chatgpt-wayland" chatgpt opd-chatgpt-wayland
  echo 'Desktop launchers checked. Enable the extension only inside GNOME 50 after logging in again.'
  ;;
*) printf 'Usage: %s {check|system|desktop}\n' "$0" >&2; exit 2 ;;
esac
