#!/bin/bash
# SPDX-License-Identifier: MIT
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
dest="${XDG_CONFIG_HOME:-$HOME/.config}/ibus/rime"
mkdir -p -- "$dest"
temp=$(mktemp -d); trap 'rm -rf -- "$temp"' EXIT
rev=fbcc4a40e88062ec5924df7b302dc4c0e9f45359
git init -q "$temp/source"; git -C "$temp/source" remote add origin https://github.com/iDvel/rime-ice.git
git -C "$temp/source" fetch --depth=1 origin "$rev"
git -C "$temp/source" checkout --detach -q FETCH_HEAD
[[ $(git -C "$temp/source" rev-parse HEAD) == "$rev" ]]
printf 'patch:\n  schema_list:\n    - schema: opd_ice\n' > "$temp/default.custom.yaml"
files=(rime_ice.dict.yaml cn_dicts/8105.dict.yaml cn_dicts/base.dict.yaml cn_dicts/ext.dict.yaml cn_dicts/tencent.dict.yaml cn_dicts/others.dict.yaml)
check() { [[ ! -L $2 ]] && { [[ ! -e $2 ]] || cmp -s -- "$1" "$2"; }; }
for f in "${files[@]}"; do check "$temp/source/$f" "$dest/$f" || { echo "Refusing to overwrite $f"; exit 1; }; done
check "$root/overlay/opd_ice.schema.yaml" "$dest/opd_ice.schema.yaml" || exit 1
check "$temp/default.custom.yaml" "$dest/default.custom.yaml" || { echo 'Merge schema_id opd_ice into existing Rime settings manually.'; exit 1; }
for f in "${files[@]}"; do install -D -m 0644 -- "$temp/source/$f" "$dest/$f"; done
install -m 0644 -- "$root/overlay/opd_ice.schema.yaml" "$temp/default.custom.yaml" "$dest/"
echo 'Add Rime in GNOME Keyboard settings, then deploy Rime from its input menu.'
