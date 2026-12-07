#!/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
src=${1:?Pass an unused build directory}; mkdir -- "$src"; cd -- "$src"
git init -q
git remote add origin https://github.com/Osilvfe/linux.git
rev=77f2f22ff4f924640fb06d8818e22385ea17974a
git fetch --depth=1 origin "$rev"
git checkout --detach -q FETCH_HEAD
[[ $(git rev-parse HEAD) == "$rev" ]]
git apply --check "$root/kernel/0001-sc8547-lock-order.patch" "$root/kernel/0002-iris-decode-order.patch"
git apply "$root/kernel/0001-sc8547-lock-order.patch" "$root/kernel/0002-iris-decode-order.patch"
if [[ ${WITH_EXPERIMENTAL_POGO:-0} == 1 ]]; then
  git apply --check "$root/kernel/0003-pogo-ble-address.patch"
  git apply "$root/kernel/0003-pogo-ble-address.patch"
fi
cp "$root/kernel/opd2404.config" .config
scripts/config --disable LOCALVERSION_AUTO --set-str LOCALVERSION "-opd2404"
args=(ARCH=arm64)
if [[ $(uname -m) != aarch64 ]]; then args+=(CROSS_COMPILE="${CROSS_COMPILE:-aarch64-linux-gnu-}"); fi
make "${args[@]}" olddefconfig
make "${args[@]}" -j"${JOBS:-4}" Image dtbs modules
mkdir module-tree
make "${args[@]}" INSTALL_MOD_PATH="$PWD/module-tree" modules_install
printf 'Built: %s\n' "$PWD/arch/arm64/boot/Image" "$PWD/module-tree"
