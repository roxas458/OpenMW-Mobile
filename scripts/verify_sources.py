#!/usr/bin/env python3
"""Verify the root engine layout and optionally compare original imported files."""
import argparse
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
BASE = "5bdec8c18d50be37dfefe7a310ba92c1a4e1cf18"
ARCHIVED = {".github", ".gitlab-ci.yml", ".gitlab", ".readthedocs.yaml",
            ".git-blame-ignore-revs", ".gitignore", "README.md"}

def git(*args):
    return subprocess.check_output(["git", "-C", str(ROOT), *args])

def entries(tree):
    result = {}
    for raw in git("ls-tree", "-r", "-z", tree).split(b"\0"):
        if raw:
            meta, path = raw.split(b"\t", 1)
            result[path.decode("utf-8", "surrogateescape")] = meta
    return result

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--baseline", action="store_true", help="compare original file hashes and modes")
    args = parser.parse_args()
    errors = []
    required = ("CMakeLists.txt", "AUTHORS.md", "LICENSE", "apps/openmw/main.cpp",
                "components/files/fixedpath.hpp", "docs/mainpage.hpp.cmake",
                "platform/android/upstream/LICENSE",
                "platform/android/upstream/source/app/build.gradle",
                "platform/android/upstream/source/buildscripts/build.sh")
    for name in required:
        if not (ROOT / name).is_file():
            errors.append(f"Missing: {name}")
    if (ROOT / "engine/openmw").exists() or (ROOT / ".gitmodules").exists():
        errors.append("Legacy source layout found")
    current = entries("HEAD")
    if any(meta.startswith(b"160000 ") for meta in current.values()):
        errors.append("Unexpected gitlink in tracked files")
    if args.baseline:
        original = entries(BASE + ":engine/openmw")
        android = entries(BASE + ":platform/android/upstream")
        for path, meta in original.items():
            dest = "upstream-meta/openmw/" + path if path.split("/")[0] in ARCHIVED else path
            if current.get(dest) != meta:
                errors.append(f"OpenMW baseline differs: {dest}")
        for path, meta in android.items():
            dest = "platform/android/upstream/" + path
            if current.get(dest) != meta:
                errors.append(f"Android baseline differs: {dest}")
        print(f"Compared {len(original)} OpenMW and {len(android)} Android files")
    for error in errors:
        print(error, file=sys.stderr)
    if not errors:
        print("Source layout OK")
    return int(bool(errors))

if __name__ == "__main__":
    sys.exit(main())
