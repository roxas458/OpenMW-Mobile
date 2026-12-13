#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ "$(uname -s)" == Darwin ]] || { echo "macOS with Xcode is required." >&2; exit 2; }
command -v cmake >/dev/null
xcrun --sdk iphoneos --show-sdk-path >/dev/null
MODE="${1:-}"
COMMON=(-G Xcode -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO)
case "$MODE" in
probe)
    cmake -S "$ROOT/platform/ios/probe" -B "$ROOT/build/ios/probe" "${COMMON[@]}"
    cmake --build "$ROOT/build/ios/probe" --config Debug
    ;;
engine)
    python3 "$ROOT/scripts/verify_sources.py"
    PREFIX="${2:-}"
    [[ "$PREFIX" == /* && -d "$PREFIX" ]] || { echo "Supply an absolute iOS dependency prefix." >&2; exit 2; }
    # Experimental configuration only; upstream desktop assumptions may fail.
    cmake -S "$ROOT/engine/openmw" -B "$ROOT/build/ios/engine" "${COMMON[@]}" \
        -DCMAKE_PREFIX_PATH="$PREFIX" -DBUILD_OPENMW=ON -DBUILD_LAUNCHER=OFF \
        -DBUILD_WIZARD=OFF -DBUILD_MWINIIMPORTER=OFF -DBUILD_OPENCS=OFF \
        -DBUILD_ESSIMPORTER=OFF -DBUILD_BSATOOL=OFF -DBUILD_ESMTOOL=OFF \
        -DBUILD_NIFTEST=OFF -DBUILD_NAVMESHTOOL=OFF -DBUILD_BULLETOBJECTTOOL=OFF \
        -DBUILD_COMPONENTS_TESTS=OFF -DBUILD_OPENMW_TESTS=OFF -DUSE_LUAJIT=OFF
    ;;
*) echo "Usage: $0 probe|engine /absolute/ios-dependencies" >&2; exit 2;;
esac
