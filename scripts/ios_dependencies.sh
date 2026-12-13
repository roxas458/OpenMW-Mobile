#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ "$(uname -s)" == Darwin ]] || { echo "macOS/Xcode required" >&2; exit 2; }
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
SRC="$ROOT/build/ios/deps/src"
BLD="$ROOT/build/ios/deps/build"
PREFIX="$ROOT/build/ios/deps/prefix"
JOBS="${JOBS:-4}"
[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || exit 2
mkdir -p "$SRC" "$BLD" "$PREFIX"
fetch_sources() {
    while read -r name url rev; do
        [[ -n "$name" && "$name" != \#* ]] || continue
        dest="$SRC/$name"
        if [[ ! -d "$dest/.git" ]]; then
            git init "$dest"
            git -C "$dest" remote add origin "$url"
            git -C "$dest" fetch --depth 1 origin "$rev"
            git -C "$dest" checkout --detach FETCH_HEAD
        fi
        [[ "$(git -C "$dest" rev-parse HEAD)" == "$rev" ]] || { echo "Wrong revision: $name" >&2; exit 3; }
        [[ -z "$(git -C "$dest" status --porcelain --untracked-files=no)" ]] || { echo "Modified source: $name" >&2; exit 3; }
    done < "$ROOT/platform/ios/dependencies/sources.tsv"
}
build_cmake() {
    local name="$1" source="$2"; shift 2
    cmake -S "$source" -B "$BLD/$name" -G Xcode \
        -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT="$SDK" \
        -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
        -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_PREFIX_PATH="$PREFIX" \
        -DCMAKE_INSTALL_LIBDIR=lib -DBUILD_SHARED_LIBS=OFF "$@"
    cmake --build "$BLD/$name" --config Release --parallel "$JOBS"
    cmake --install "$BLD/$name" --config Release
}
case "${1:-}" in
fetch) fetch_sources ;;
core)
    fetch_sources
    build_cmake SDL "$SRC/SDL" -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST=OFF
    build_cmake bullet "$SRC/bullet" -DBUILD_BULLET2_DEMOS=OFF -DBUILD_CPU_DEMOS=OFF \
        -DBUILD_OPENGL3_DEMOS=OFF -DBUILD_UNIT_TESTS=OFF -DBUILD_EXTRAS=OFF \
        -DBUILD_PYBULLET=OFF -DUSE_DOUBLE_PRECISION=ON -DBULLET2_MULTITHREADING=ON \
        -DINSTALL_LIBS=ON
    build_cmake openal "$SRC/openal" -DLIBTYPE=STATIC -DALSOFT_EXAMPLES=OFF \
        -DALSOFT_UTILS=OFF -DALSOFT_TESTS=OFF -DALSOFT_BACKEND_COREAUDIO=ON
    build_cmake lz4 "$SRC/lz4/build/cmake" -DBUILD_STATIC_LIBS=ON -DBUILD_SHARED_LIBS=OFF \
        -DLZ4_BUILD_CLI=OFF -DLZ4_BUILD_LEGACY_LZ4C=OFF
    build_cmake lua "$ROOT/platform/ios/dependencies/lua" -DLUA_SOURCE_DIR="$SRC/lua"
    ;;
ffmpeg)
    fetch_sources
    mkdir -p "$BLD/ffmpeg"
    cd "$BLD/ffmpeg"
    "$SRC/ffmpeg/configure" --prefix="$PREFIX" --target-os=darwin --arch=aarch64 \
        --enable-cross-compile --cc="$(xcrun --sdk iphoneos -f clang)" \
        --sysroot="$SDK" --extra-cflags="-arch arm64 -miphoneos-version-min=15.0" \
        --extra-ldflags="-arch arm64 -miphoneos-version-min=15.0" \
        --enable-static --disable-shared --enable-pic --enable-version3 \
        --disable-programs --disable-doc --disable-autodetect --disable-asm \
        --disable-everything --enable-decoder=mp3,bink,binkaudio_rdft,binkaudio_dct,pcm_s16le,pcm_u8,vorbis,opus,vp8,vp9 \
        --enable-demuxer=mp3,bink,wav,ogg,matroska --disable-network
    make -j"$JOBS"
    make install
    ;;
*) echo "Usage: $0 fetch|core|ffmpeg" >&2; exit 2 ;;
esac
