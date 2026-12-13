#!/usr/bin/env python3
"""Check source layout and preserve exact provenance for both import modes."""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
PINS = {
    "engine/openmw": ("f4bec41444214a7903bebd178389ca22ca13f646", "c22927e46920fe2c2e26e8ac4272135d60eb6a76"),
    "platform/android/upstream": ("07c35f1c54b1ce7b4acf7342d068dfe65131bd86", "079c6289cd1b8d2bd0b2e3c6459f2d5a77cceb01"),
}
def git(path, *args):
    return subprocess.check_output(["git", "-C", str(path), *args], text=True, stderr=subprocess.STDOUT).strip()

def main():
    errors = []
    root_tree = git(ROOT, "write-tree") if "--index" in sys.argv else "HEAD"
    for name, (revision, baseline) in PINS.items():
        path = ROOT / name
        try:
            entry = git(ROOT, "ls-tree", root_tree, "--", name).split()
            if len(entry) < 3:
                raise RuntimeError("source entry missing")
            if entry[0] == "160000":
                if entry[2] != revision or not (path / ".git").exists() or git(path, "rev-parse", "HEAD") != revision:
                    raise RuntimeError("initialize pinned submodule")
                print(f"OK {name}: submodule {revision}")
            elif entry[0] == "040000":
                if (path / ".git").exists():
                    raise RuntimeError("unexpected nested repository")
                if entry[2] == baseline:
                    print(f"OK {name}: exact imported tree {baseline}")
                else:
                    print(f"OK {name}: tracked source with downstream changes ({entry[2]}); baseline {baseline}")
            else:
                raise RuntimeError("invalid source entry mode")
            if not (path / "LICENSE").is_file():
                raise RuntimeError("LICENSE missing")
        except (OSError, RuntimeError, subprocess.CalledProcessError) as exc:
            errors.append(f"{name}: {exc}")
    for name in ("engine/openmw/AUTHORS.md", "engine/openmw/CMakeLists.txt",
                 "platform/android/upstream/source/app/build.gradle",
                 "platform/android/upstream/source/buildscripts/build.sh"):
        if not (ROOT / name).is_file():
            errors.append(f"Missing: {name}")
    for error in errors:
        print(error, file=sys.stderr)
    return int(bool(errors))

if __name__ == "__main__":
    sys.exit(main())
