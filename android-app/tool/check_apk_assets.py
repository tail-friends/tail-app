"""Read-only preflight: reject an APK whose bundled assets differ from this checkout.

Run before reusing/installing a cached APK. Hot Restart does not make the APK
archive current. Exit 1 means rebuild once; this tool never builds or deletes.
"""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile


def audit(apk: Path, assets: Path) -> dict:
    missing, stale, empty = [], [], []
    source = [p for p in assets.rglob("*") if p.is_file()]
    with zipfile.ZipFile(apk) as archive:
        bundled = set(archive.namelist())
        for file in source:
            name = "assets/" + file.relative_to(assets).as_posix()
            key = "assets/flutter_assets/" + name
            if key not in bundled:
                missing.append(name)
                continue
            expected, actual = file.read_bytes(), archive.read(key)
            if not actual:
                empty.append(name)
            if hashlib.sha256(expected).digest() != hashlib.sha256(actual).digest():
                stale.append(name)
    return {"asset_count": len(source), "missing": sorted(missing),
            "stale": sorted(stale), "empty": sorted(empty),
            "ok": not (missing or stale or empty)}


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", type=Path, default=root / "build/app/outputs/flutter-apk/app-debug.apk")
    args = parser.parse_args()
    if not args.apk.is_file():
        print("APK가 없습니다. 필요한 Debug APK를 먼저 빌드하세요.")
        return 1
    result = audit(args.apk, root / "assets")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
