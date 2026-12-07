"""Run with: python -B -m unittest discover -s tool -p 'test_check_apk_assets.py'."""
import tempfile
import unittest
import zipfile
from pathlib import Path

from check_apk_assets import audit


class ApkAssetPreflightTest(unittest.TestCase):
    def test_missing_empty_and_stale_assets_reject_cached_apk(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            assets = root / "assets"
            assets.mkdir()
            for name in ("missing.svg", "empty.svg", "stale.svg"):
                (assets / name).write_bytes(b"current asset")
            apk = root / "fixture.apk"
            with zipfile.ZipFile(apk, "w") as bundle:
                bundle.writestr("assets/flutter_assets/assets/empty.svg", b"")
                bundle.writestr("assets/flutter_assets/assets/stale.svg", b"older asset")
            result = audit(apk, assets)
            self.assertFalse(result["ok"])
            self.assertEqual(result["missing"], ["assets/missing.svg"])
            self.assertEqual(result["empty"], ["assets/empty.svg"])
            self.assertEqual(result["stale"], ["assets/empty.svg", "assets/stale.svg"])

    def test_matching_nested_assets_accept_apk_without_touching_source(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            assets = root / "assets"
            (assets / "icons").mkdir(parents=True)
            source = assets / "icons" / "feed.svg"
            source.write_bytes(b"current asset")
            original_mtime = source.stat().st_mtime_ns
            apk = root / "fixture.apk"
            with zipfile.ZipFile(apk, "w") as bundle:
                bundle.writestr("assets/flutter_assets/assets/icons/feed.svg", source.read_bytes())
            self.assertTrue(audit(apk, assets)["ok"])
            self.assertEqual(source.stat().st_mtime_ns, original_mtime)


if __name__ == "__main__":
    unittest.main()
