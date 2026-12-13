#!/usr/bin/env python3
"""Verify the checked-out upstream revisions without downloading game data."""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
PINS = {
    "engine/openmw": "f4bec41444214a7903bebd178389ca22ca13f646",
    "platform/android/upstream": "07c35f1c54b1ce7b4acf7342d068dfe65131bd86",
}

def git(path, *args):
    return subprocess.check_output(["git", "-C", str(path), *args], text=True, stderr=subprocess.STDOUT).strip()

def main():
    errors = []
    for name, revision in PINS.items():
        path = ROOT / name
        try:
            if not (path / ".git").exists():
                raise RuntimeError("submodule not initialized")
            actual = git(path, "rev-parse", "HEAD")
            if actual != revision:
                raise RuntimeError(f"expected {revision}, got {actual}")
            if not (path / "LICENSE").is_file():
                raise RuntimeError("LICENSE missing")
            print(f"OK {name}: {actual}")
        except (OSError, RuntimeError, subprocess.CalledProcessError) as exc:
            errors.append(f"{name}: {exc}")
    if not (ROOT / "engine/openmw/CMakeLists.txt").is_file():
        errors.append("OpenMW CMakeLists.txt missing")
    for error in errors:
        print(error, file=sys.stderr)
    return int(bool(errors))

if __name__ == "__main__":
    sys.exit(main())
