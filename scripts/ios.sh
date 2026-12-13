#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ "$(uname -s)" == Darwin ]] || { echo "macOS with Xcode is required." >&2; exit 2; }
command -v cmake >/dev/null
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
MODE="${1:-}"
PREFIX="${2:-$ROOT/build/ios/deps/prefix}"
COMMON=(-G Xcode -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT="$SDK" -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO)
case "$MODE" in
probe)
    cmake -S "$ROOT/platform/ios/probe" -B "$ROOT/build/ios/probe" "${COMMON[@]}"
    cmake --build "$ROOT/build/ios/probe" --config Debug
    ;;
sdl-probe)
    [[ -d "$PREFIX" ]] || { echo "Run ios_dependencies.sh core first" >&2; exit 2; }
    cmake -S "$ROOT/platform/ios/sdl-probe" -B "$ROOT/build/ios/sdl-probe" "${COMMON[@]}" -DCMAKE_PREFIX_PATH="$PREFIX"
    cmake --build "$ROOT/build/ios/sdl-probe" --config Debug
    ;;
stage)
    python3 "$ROOT/scripts/prepare_ios_engine.py"
    ;;
engine)
    STAGE="$ROOT/build/ios/engine-source"
    [[ -f "$STAGE/.openmw-mobile-source" ]] || { echo "Run ios.sh stage first" >&2; exit 2; }
    [[ "$PREFIX" == /* && -d "$PREFIX" ]] || { echo "Supply an absolute iOS dependency prefix." >&2; exit 2; }
    echo "Experimental configuration: OSG/MyGUI/OpenGL adapter and Apple bundle port remain blockers." >&2
    cmake -S "$STAGE" -B "$ROOT/build/ios/engine" "${COMMON[@]}" \
        -DCMAKE_PREFIX_PATH="$PREFIX" -DBUILD_OPENMW=ON -DBUILD_LAUNCHER=OFF \
        -DBUILD_WIZARD=OFF -DBUILD_MWINIIMPORTER=OFF -DBUILD_OPENCS=OFF \
        -DBUILD_ESSIMPORTER=OFF -DBUILD_BSATOOL=OFF -DBUILD_ESMTOOL=OFF \
        -DBUILD_NIFTEST=OFF -DBUILD_NAVMESHTOOL=OFF -DBUILD_BULLETOBJECTTOOL=OFF \
        -DBUILD_COMPONENTS_TESTS=OFF -DBUILD_OPENMW_TESTS=OFF -DUSE_LUAJIT=OFF
    ;;
*) echo "Usage: $0 probe|sdl-probe [prefix]|stage|engine [prefix]" >&2; exit 2;;
esac
