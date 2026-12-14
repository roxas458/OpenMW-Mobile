#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ "$(uname -s)" == Darwin ]] || { echo "macOS with Xcode is required." >&2; exit 2; }
command -v cmake >/dev/null
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
MODE="${1:-}"
PREFIX="${2:-$ROOT/build/ios/deps/prefix}"
COMMON=(-G Xcode -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_SYSTEM_PROCESSOR=arm64 -DCMAKE_OSX_SYSROOT="$SDK" -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO)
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
    GL_INCLUDE="${OPENMW_IOS_GL_INCLUDE_DIR:-$PREFIX/include}"
    GL_LIBRARY="${OPENMW_IOS_GL_LIBRARY:-$PREFIX/lib/libGL.a}"
    [[ -f "$GL_INCLUDE/GL/gl.h" && -f "$GL_LIBRARY" ]] || { echo "Build or supply an iOS ARM64 desktop GL compatibility provider first." >&2; exit 3; }
    cmake -S "$STAGE" -B "$ROOT/build/ios/engine" "${COMMON[@]}" \
        -DCMAKE_PREFIX_PATH="$PREFIX" -DOPENMW_IOS_GL_INCLUDE_DIR="$GL_INCLUDE" \
        -DOPENMW_IOS_GL_LIBRARY="$GL_LIBRARY" -DOPENMW_GL4ES_MANUAL_INIT=ON -DOSG_STATIC=ON -DMYGUI_STATIC=ON -DBULLET_STATIC=ON \
        -DOPENMW_USE_SYSTEM_SQLITE3=OFF -DOPENMW_USE_SYSTEM_YAML_CPP=OFF \
        -DBUILD_OPENMW=ON -DBUILD_LAUNCHER=OFF \
        -DBUILD_WIZARD=OFF -DBUILD_MWINIIMPORTER=OFF -DBUILD_OPENCS=OFF \
        -DBUILD_ESSIMPORTER=OFF -DBUILD_BSATOOL=OFF -DBUILD_ESMTOOL=OFF \
        -DBUILD_NIFTEST=OFF -DBUILD_NAVMESHTOOL=OFF -DBUILD_BULLETOBJECTTOOL=OFF \
        -DBUILD_COMPONENTS_TESTS=OFF -DBUILD_OPENMW_TESTS=OFF -DUSE_LUAJIT=OFF
    ;;
build-engine)
    cmake --build "$ROOT/build/ios/engine" --config Release --target openmw --parallel "${JOBS:-2}"
    ;;
metal-probe)
    cmake -S "$ROOT/platform/ios/metal-probe" -B "$ROOT/build/ios/metal-probe" "${COMMON[@]}"
    cmake --build "$ROOT/build/ios/metal-probe" --config Debug
    ;;
*) echo "Usage: $0 probe|sdl-probe [prefix]|stage|engine [prefix]|build-engine|metal-probe" >&2; exit 2;;
esac
