#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$ROOT/build/android/source"
MODE="${1:-}"
case "$MODE" in prepare|native|package) ;; *) echo "Usage: $0 prepare|native|package" >&2; exit 2;; esac
[[ "$(uname -s)" == Linux ]] || { echo "Use Linux x86_64 or WSL2." >&2; exit 2; }
[[ "$(uname -m)" == x86_64 ]] || { echo "Upstream NDK setup expects Linux x86_64." >&2; exit 2; }
python3 "$ROOT/scripts/verify_sources.py"
PIN="$(git -C "$ROOT" rev-parse HEAD:platform/android/upstream)"
ENGINE_REV="$(git -C "$ROOT" rev-parse HEAD)"
BUILD_KEY="$PIN:$ENGINE_REV"
ENGINE_ARCHIVE="$ROOT/build/android/openmw-$ENGINE_REV.tar.gz"
STAMP="$ROOT/build/android/source-revision"
if [[ ! -d "$WORK" ]]; then
    mkdir -p "$ROOT/build/android"
    TMP="$(mktemp -d "$ROOT/build/android/stage.XXXXXX")"
    trap 'rm -rf "$TMP"' EXIT
    git -C "$ROOT" archive "$PIN" source | tar -xf - -C "$TMP"
    mv "$TMP/source" "$WORK"
    printf '%s\n' "$BUILD_KEY" > "$STAMP"
fi
[[ -f "$STAMP" && "$(cat "$STAMP")" == "$BUILD_KEY" ]] || { echo "Staged source mismatch; move build/android aside and retry." >&2; exit 3; }
[[ -f "$WORK/buildscripts/build.sh" && -f "$WORK/app/build.gradle" ]] || exit 3
# The imported Android snapshot stored shell entry points without executable
# bits. Normalize only the staged build scripts, never downloaded binaries.
find "$WORK/buildscripts" -type f -name '*.sh' -exec chmod u+x {} +
chmod u+x "$WORK/gradlew"
if [[ ! -f "$ENGINE_ARCHIVE" ]]; then
    git -C "$ROOT" archive --format=tar.gz --prefix=openmw/ -o "$ENGINE_ARCHIVE.tmp" "$ENGINE_REV" -- \
        CMakeLists.txt AUTHORS.md LICENSE apps components cmake extern files docs scripts CI
    mv "$ENGINE_ARCHIVE.tmp" "$ENGINE_ARCHIVE"
fi
export OPENMW_MOBILE_SOURCE_ARCHIVE="$ENGINE_ARCHIVE"
if [[ "$MODE" == prepare ]]; then
    printf 'Android source staged at %s\n' "$WORK"
    exit 0
fi
if [[ "$MODE" == native ]]; then
    for cmd in cmake make gcc g++ git python3 wget curl unzip patch envsubst perl; do
        command -v "$cmd" >/dev/null || { echo "Missing tool: $cmd" >&2; exit 4; }
    done
    JOBS="${JOBS:-2}"
    [[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || exit 2
    cd "$WORK/buildscripts"
    bash ./build.sh --arch arm64 --release --lto --jobs "$JOBS"
    python3 "$ROOT/scripts/verify_android_payload.py" "$WORK"
    exit 0
fi
command -v java >/dev/null || { echo "JDK 17 required." >&2; exit 4; }
python3 "$ROOT/scripts/verify_android_payload.py" "$WORK"
cd "$WORK"
# The upstream SHA and shader/launcher gates are deliberately retained.
bash ./gradlew --no-daemon :app:verifyOpenMwPayload :app:assembleMainlineDebug -PopenmwTestIdSuffix=.mobiledev
find app/build/outputs/apk -type f -name '*.apk' -print
