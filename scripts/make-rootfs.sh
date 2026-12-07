#!/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail
[[ $(uname -m) == aarch64 ]] || { echo 'Use an ARM64 Ubuntu host.' >&2; exit 1; }
out=${1:?Pass an unused .tar.zst output path}
[[ $out == *.tar.zst && ! -e $out && ! -L $out ]] || exit 1
keyring=/usr/share/keyrings/ubuntu-archive-keyring.gpg
test -r "$keyring"
command -v mmdebstrap >/dev/null
command -v zstd >/dev/null
temp=$(mktemp -d); trap 'rm -rf -- "$temp"' EXIT
target=$temp/rootfs.tar.zst
mmdebstrap --variant=minbase --architectures=arm64 \
  --components=main,universe --keyring="$keyring" \
  --include=ubuntu-desktop-minimal,gnome-session,gdm3,dbus-user-session,network-manager,bluez,pipewire-audio,alsa-ucm-conf,ibus-gtk3,ibus-libpinyin,ibus-rime,librime-bin,systemd-timesyncd,libavcodec62 \
  resolute "$target" 'https://ports.ubuntu.com/ubuntu-ports/'
(set -C; cat "$target" > "$out")
sha256sum "$out"
echo 'Clean userspace only: no credentials, board firmware, boot image or flash operations.'
