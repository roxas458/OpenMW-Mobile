#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UP="$ROOT/platform/android/upstream"
WORK="$ROOT/build/android/source"
MODE="${1:-}"
case "$MODE" in prepare|native|package) ;; *) echo "Usage: $0 prepare|native|package" >&2; exit 2;; esac
[[ "$(uname -s)" == Linux ]] || { echo "Use Linux x86_64 or WSL2." >&2; exit 2; }
[[ "$(uname -m)" == x86_64 ]] || { echo "Upstream NDK setup expects Linux x86_64." >&2; exit 2; }
python3 "$ROOT/scripts/verify_sources.py"
ENTRY_MODE="$(git -C "$ROOT" ls-tree HEAD -- platform/android/upstream | cut -d' ' -f1)"
if [[ "$ENTRY_MODE" == 160000 ]]; then
    PIN="$(git -C "$UP" rev-parse HEAD)"
else
    PIN="$(git -C "$ROOT" rev-parse HEAD:platform/android/upstream)"
fi
STAMP="$ROOT/build/android/source-revision"
if [[ ! -d "$WORK" ]]; then
    mkdir -p "$ROOT/build/android"
    TMP="$(mktemp -d "$ROOT/build/android/stage.XXXXXX")"
    trap 'rm -rf "$TMP"' EXIT
    if [[ "$ENTRY_MODE" == 160000 ]]; then
        git -C "$UP" archive "$PIN" source | tar -xf - -C "$TMP"
    else
        git -C "$ROOT" archive "$PIN" source | tar -xf - -C "$TMP"
    fi
    mv "$TMP/source" "$WORK"
    printf '%s\n' "$PIN" > "$STAMP"
fi
[[ -f "$STAMP" && "$(cat "$STAMP")" == "$PIN" ]] || { echo "Staged source mismatch; move build/android aside and retry." >&2; exit 3; }
[[ -f "$WORK/buildscripts/build.sh" && -f "$WORK/app/build.gradle" ]] || exit 3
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
