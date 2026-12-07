#!/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail
out=${1:?Pass an unused build directory}; mkdir -- "$out"; cd -- "$out"
rev=38b59e5ed90dc64520ac550f05f6230e48d9f441
git init -q source; git -C source remote add origin https://github.com/radxa-pkg/qcom-va-driver.git
git -C source fetch --depth=1 origin "$rev"
git -C source checkout --detach -q FETCH_HEAD
[[ $(git -C source rev-parse HEAD) == "$rev" ]]
meson setup build source --buildtype=release -Dgpu_copy=enabled -Dcdsp_vpp=disabled -Dvulkan_vpp=disabled
meson compile -C build
sha256sum build/qcom_drv_video.so
