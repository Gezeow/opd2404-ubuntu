#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import argparse
import os
from pathlib import Path
import re
import tempfile

fixed = {
    "novatek/DT-novatek-nt36532.bin",
    "awinic/caihong-aw88261-acf.bin",
    "awinic/caihong-aw88261-speaker-cal.bin",
    "qcom/sm8650/SM8650-MTP-tplg.bin",
    "qcom/sm8650/Oneplus/caihong/vpu33_4v.mbn",
}
adsp = re.compile(r"qcom/sm8650/Oneplus/caihong/adsp(?:_dtb)?\.(?:mbn|b[0-9]{2})")

def candidates(source):
    items = [name for name in sorted(fixed) if (source / name).exists()]
    base = source / "qcom/sm8650/Oneplus/caihong"
    if base.is_dir():
        items.extend(sorted(str(p.relative_to(source)) for p in base.iterdir()
                            if adsp.fullmatch(str(p.relative_to(source)))))
    if not items:
        raise SystemExit("No allowlisted firmware found.")
    return items

def layout(source, root):
    result = []
    for name in candidates(source):
        p, q = source / name, root / name
        if not p.is_file() or p.is_symlink() or not p.resolve().is_relative_to(source) or not p.stat().st_size:
            raise SystemExit(f"Unsafe or empty source: {name}")
        if not q.resolve().is_relative_to(root) or q.is_symlink():
            raise SystemExit(f"Unsafe destination: {name}")
        if q.exists() and (not q.is_file() or q.read_bytes() != p.read_bytes()):
            raise SystemExit(f"Refusing to overwrite different firmware: {name}")
        result.append((p, q))
    return result

def main():
    ap = argparse.ArgumentParser(description="Import pre-extracted model-matched firmware files only.")
    ap.add_argument("source", type=Path)
    ap.add_argument("firmware_root", type=Path, help="e.g. a staging directory or /usr/lib/firmware")
    ap.add_argument("--apply", action="store_true")
    args = ap.parse_args()
    src, root = args.source.resolve(strict=True), args.firmware_root.resolve()
    for p, q in layout(src, root):
        print(q.relative_to(root))
        if not args.apply or q.exists():
            continue
        q.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=q.parent) as t:
            t.write(p.read_bytes())
            t.flush()
            os.chmod(t.name, 0o644)
            os.link(t.name, q)
    if not args.apply:
        print("Preview only. No firmware was written.")

if __name__ == "__main__":
    main()
