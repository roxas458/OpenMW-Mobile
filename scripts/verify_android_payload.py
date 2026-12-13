#!/usr/bin/env python3
"""Check generated Android payload; do not rewrite upstream checksums."""
import hashlib
from pathlib import Path
import struct
import sys

LIBS = ("libopenmw.so", "libopenal.so", "libSDL2.so", "libGL.so",
        "libcollada-dom2.5-dp.so", "libc++_shared.so")
PIN = "f4bec41444214a7903bebd178389ca22ca13f646"

def verify(source):
    app = source / "app/src/main"
    errors = []
    for name in LIBS:
        path = app / "jniLibs/arm64-v8a" / name
        if not path.is_file():
            errors.append(f"missing: {path}")
            continue
        with path.open("rb") as stream:
            header = stream.read(20)
        if (len(header) < 20 or header[:6] != b"\x7fELF\x02\x01"
                or struct.unpack_from("<H", header, 18)[0] != 183):
            errors.append(f"not AArch64 ELF64: {path}")
    assets = app / "assets"
    required = ("libopenmw/resources/version",
                "libopenmw/openmw/defaults.bin",
                "libopenmw/openmw/openmw.base.cfg",
                "libopenmw/openmw/openmw-engine-version.txt",
                "libopenmw/openmw/gamecontrollerdb.txt",
                "libopenmw/3rdparty-licenses.txt",
                "android_omwfx/android_optics_051.omwfx")
    for name in required:
        if not (assets / name).is_file():
            errors.append(f"missing asset: {name}")
    marker = assets / "libopenmw/openmw/openmw-engine-version.txt"
    if marker.is_file() and PIN not in marker.read_text(errors="replace"):
        errors.append("engine source marker mismatch")
    lib = app / "jniLibs/arm64-v8a/libopenmw.so"
    checksum = source / "buildscripts/openmw-051-0522-libopenmw.sha256"
    if lib.is_file() and checksum.is_file():
        parts = checksum.read_text().split()
        with lib.open("rb") as stream:
            digest = hashlib.file_digest(stream, "sha256").hexdigest()
        if not parts or digest != parts[0].lower():
            errors.append("native digest differs from upstream release; requires provenance review, not a bypass")
    else:
        errors.append("release checksum or native library missing")
    return errors

if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: verify_android_payload.py <staged source>")
    failures = verify(Path(sys.argv[1]))
    for error in failures:
        print(error, file=sys.stderr)
    if not failures:
        print("Basic ARM64 payload checks passed; upstream Gradle gate still required.")
    sys.exit(bool(failures))
