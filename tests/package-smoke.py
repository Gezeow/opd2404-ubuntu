#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import importlib.util
from pathlib import Path
import subprocess
import tempfile
import unittest

root = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("firmware", root/"scripts/import-firmware.py")
fw = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fw)

class FirmwareTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.dir = Path(self.temp.name)
        self.src, self.dst = self.dir/"input", self.dir/"output"
        self.name = "novatek/DT-novatek-nt36532.bin"
        self.p = self.src/self.name
        self.p.parent.mkdir(parents=True)
        self.p.write_bytes(b"synthetic only")

    def test_preview_and_copy(self):
        (self.src/"never-copy.key").write_text("synthetic exclusion")
        self.assertEqual([x.name for x,_ in fw.layout(self.src,self.dst)], [self.p.name])
        self.assertFalse(self.dst.exists())
        base = ["python3",str(root/"scripts/import-firmware.py"),str(self.src),str(self.dst)]
        subprocess.run(base,check=True,capture_output=True)
        self.assertFalse(self.dst.exists())
        subprocess.run(base+["--apply"],check=True,capture_output=True)
        self.assertEqual((self.dst/self.name).read_bytes(), self.p.read_bytes())
        self.assertFalse((self.dst/"never-copy.key").exists())
        subprocess.run(base+["--apply"],check=True,capture_output=True)

    def test_reject_existing_difference(self):
        q = self.dst / self.name
        q.parent.mkdir(parents=True)
        q.write_bytes(b"different")
        with self.assertRaises(SystemExit):
            fw.layout(self.src,self.dst)
        self.assertEqual(q.read_bytes(), b"different")

    def test_reject_link(self):
        fake = self.dir/"outside"
        fake.write_bytes(b"outside")
        self.p.unlink()
        self.p.symlink_to(fake)
        with self.assertRaises(SystemExit):
            fw.layout(self.src,self.dst)

if __name__ == "__main__":
    unittest.main()
