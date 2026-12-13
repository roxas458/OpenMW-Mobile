#!/usr/bin/env python3
"""Stage the committed engine, including native iOS changes."""
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "build/ios/engine-source"
SOURCE_PATHS = [".clang-format",".clang-tidy",".editorconfig",".resubmitted_merge_requests.txt","AUTHORS.md","CHANGELOG.md","CI","CMakeLists.txt","CONTRIBUTING.md","LICENSE","apps","cmake","components","docker","docs","extern","files","manual","scripts"]

def replace(path, before, after):
    text = path.read_text()
    if text.count(before) != 1:
        raise RuntimeError(f"Unexpected upstream context: {path}")
    path.write_text(text.replace(before, after, 1))

def main():
    subprocess.run([sys.executable, str(ROOT / "scripts/verify_sources.py")], check=True)
    if DEST.exists():
        raise RuntimeError("Staged source exists; move build/ios/engine-source aside before restaging")
    DEST.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=DEST.parent) as temp:
        stage = Path(temp) / "source"
        stage.mkdir()
        archive = Path(temp) / "source.tar"
        revision = subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True).strip()
        subprocess.run(["git", "-C", str(ROOT), "archive", "--format=tar", "-o", str(archive),
                        revision, "--", *SOURCE_PATHS], check=True)
        subprocess.run(["tar", "-xf", str(archive), "-C", str(stage)], check=True)
        (stage / ".openmw-mobile-source").write_text(revision + "\n")
        stage.rename(DEST)
    print(f"Staged iOS engine sources: {DEST}")

if __name__ == "__main__":
    main()
