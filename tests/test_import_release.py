import gzip
import io
import json
import os
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest.mock import patch

from tools import import_release as importer


class ReleaseTest(unittest.TestCase):
    def setUp(self):
        repo = tempfile.TemporaryDirectory()
        self.addCleanup(repo.cleanup)
        self.addCleanup(os.chdir, os.getcwd())
        os.chdir(repo.name)
        importer.git("init", "-q", "-b", "main")
        importer.git("config", "user.name", "Test")
        importer.git("config", "user.email", "test@example.com")
        importer.git("config", "commit.gpgsign", "false")
        Path("fb_tools.php").write_bytes(b"old php")
        Path("fb_tools.bat").write_bytes(b"old bat")
        importer.git("add", ".")
        importer.git("commit", "-qm", "V0.50 30.11.2026")
        Path("fb_tools.php").write_bytes(b"downstream patch")
        importer.git("commit", "-qam", "Local fix")
        self.before = importer.git("rev-parse", "HEAD")

    def run_import(self, php, bat, *args):
        manifest = (
            "# md5_summer 03.12.2026 20:52:31 (fb_tools 0.51)\n"
            f"{importer.md5(b'new php')} *fb_tools.php\n"
            f"{importer.md5(b'new bat')} *fb_tools.bat\n"
        ).encode()
        responses = [manifest, gzip.compress(php), gzip.compress(bat)]
        self.output = io.StringIO()
        with (
            patch.object(importer, "http_get", side_effect=responses),
            redirect_stdout(self.output),
        ):
            importer.main(["--json", "--branch", "import/v{version}", *args])
        return json.loads(self.output.getvalue())

    def assert_untouched(self):
        self.assertEqual(importer.git("rev-parse", "HEAD"), self.before)
        self.assertEqual(importer.git("branch", "--list"), "* main")
        self.assertEqual(importer.git("status", "--porcelain"), "")

    def test_previous_pair_pending_even_with_local_patches(self):
        result = self.run_import(b"old php", b"old bat")
        self.assertFalse(result["changed"])
        self.assertEqual(result["status"], "pending")
        self.assert_untouched()

    def test_unknown_or_mixed_pair_fails(self):
        for php in (b"new php", b"unknown", b"downstream patch"):
            with self.subTest(php=php):
                with self.assertRaisesRegex(SystemExit, "expected"):
                    self.run_import(php, b"old bat")
                self.assertEqual(json.loads(self.output.getvalue())["status"], "error")
                self.assert_untouched()

    def test_verified_dry_run(self):
        self.assertTrue(self.run_import(b"new php", b"new bat", "--dry-run")["changed"])
        self.assert_untouched()

    def test_verified_import_and_rerun(self):
        self.assertTrue(self.run_import(b"new php", b"new bat")["changed"])
        self.assertEqual(importer.git("branch", "--show-current"), "import/v0.51")
        self.assertEqual(
            importer.git("log", "-1", "--format=%an %ai"),
            "Michael Engelke 2026-12-03 20:52:31 +0100",
        )
        self.assertEqual(Path("fb_tools.php").read_bytes(), b"new php")
        self.assertEqual(Path("fb_tools.bat").read_bytes(), b"new bat")
        self.assertEqual(self.run_import(b"", b"")["status"], "up_to_date")
