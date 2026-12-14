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
    local generator=Xcode
    local extra=()
    # libjpeg-turbo 3.0.4 installs CLI tools using Release/ instead of
    # Xcode's Release-iphoneos/. Ninja uses a single output directory.
    if [[ "$name" == jpeg ]]; then
        command -v ninja >/dev/null || { echo "Ninja is required for JPEG" >&2; exit 3; }
        generator=Ninja
        extra=(-DCMAKE_BUILD_TYPE=Release)
    fi
    cmake -S "$source" -B "$BLD/$name" -G "$generator" "${extra[@]}" \
        -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_SYSTEM_PROCESSOR=arm64 -DCMAKE_OSX_SYSROOT="$SDK" \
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
gl4es)
    fetch_sources
    # SDL owns the EAGL context; build GL4ES without its native window loader.
    cmake -S "$SRC/gl4es" -B "$BLD/gl4es" -G Xcode \
        -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_SYSTEM_PROCESSOR=arm64 -DCMAKE_OSX_SYSROOT="$SDK" \
        -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
        -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
        -DSTATICLIB=ON -DNOEGL=ON -DNOX11=ON -DNO_LOADER=ON \
        -DNO_INIT_CONSTRUCTOR=ON -DGBM=OFF -DEGL_WRAPPER=OFF -DUSE_CLOCK=OFF
    cmake --build "$BLD/gl4es" --config Release --target GL --parallel "$JOBS"
    LIB="$(find "$BLD/gl4es" -type f -name libGL.a -print -quit)"
    if [[ -z "$LIB" ]]; then
        LIB="$(find "$SRC/gl4es/lib" -type f -name libGL.a -print -quit 2>/dev/null || true)"
    fi
    [[ -n "$LIB" ]] || { echo "GL4ES static output not found" >&2; exit 3; }
    xcrun lipo -verify_arch arm64 "$LIB"
    mkdir -p "$PREFIX/lib" "$PREFIX/include/gl4es"
    cp "$LIB" "$PREFIX/lib/libGL.a"
    cp -R "$SRC/gl4es/include/GL" "$PREFIX/include/"
    cp "$SRC/gl4es/include/gl4esinit.h" "$SRC/gl4es/include/gl4eshint.h" "$PREFIX/include/gl4es/"
    ;;
graphics)
    fetch_sources
    GL_INCLUDE="${OPENMW_IOS_GL_INCLUDE_DIR:-$PREFIX/include}"
    GL_LIBRARY="${OPENMW_IOS_GL_LIBRARY:-$PREFIX/lib/libGL.a}"
    [[ -f "$GL_INCLUDE/GL/gl.h" && -f "$GL_LIBRARY" ]] || { echo "Provide an iOS ARM64 GL compatibility library and desktop GL headers first." >&2; exit 3; }
    # Keep GL2 compatibility rather than pretending OpenMW shaders are GLES-native.
    build_cmake osg "$SRC/osg" -DOPENGL_PROFILE=GL2 -DOSG_WINDOWING_SYSTEM=None \
        -DOPENGL_INCLUDE_DIR="$GL_INCLUDE" -DOPENGL_gl_LIBRARY="$GL_LIBRARY" \
        -DBUILD_OSG_APPLICATIONS=OFF -DBUILD_OSG_EXAMPLES=OFF -DBUILD_OSG_PLUGINS=ON \
        -DDYNAMIC_OPENSCENEGRAPH=OFF -DDYNAMIC_OPENTHREADS=OFF
    build_cmake mygui "$SRC/mygui" -DMYGUI_STATIC=ON -DMYGUI_RENDERSYSTEM=1 \
        -DMYGUI_BUILD_DEMOS=OFF -DMYGUI_BUILD_TOOLS=OFF -DMYGUI_BUILD_PLUGINS=OFF \
        -DMYGUI_DONT_USE_OBSOLETE=ON -DOPENGL_INCLUDE_DIR="$GL_INCLUDE" -DOPENGL_gl_LIBRARY="$GL_LIBRARY"
    ;;
support)
    fetch_sources
    build_cmake zlib "$SRC/zlib" -DZLIB_BUILD_EXAMPLES=OFF
    build_cmake png "$SRC/png" -DPNG_SHARED=OFF -DPNG_STATIC=ON -DPNG_TESTS=OFF -DPNG_TOOLS=OFF
    build_cmake jpeg "$SRC/jpeg" -DENABLE_SHARED=OFF -DENABLE_STATIC=ON -DWITH_SIMD=OFF -DWITH_TOOLS=OFF -DWITH_TESTS=OFF
    build_cmake freetype "$SRC/freetype" -DFT_DISABLE_HARFBUZZ=ON -DFT_DISABLE_BROTLI=ON -DFT_DISABLE_PNG=ON -DFT_DISABLE_BZIP2=ON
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
*) echo "Usage: $0 fetch|core|support|gl4es|graphics|ffmpeg" >&2; exit 2 ;;
esac
