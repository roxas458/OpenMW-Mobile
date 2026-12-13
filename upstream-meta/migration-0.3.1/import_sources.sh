#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Run only in a clean, non-recursive clone. Does not commit or push.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
[[ -z "$(git status --porcelain --untracked-files=all)" ]] || { echo "Clean checkout required" >&2; exit 2; }
[[ "$(cat VERSION)" == 0.3.0 ]] || { echo "Expected version 0.3.0" >&2; exit 2; }

paths=(engine/openmw platform/android/upstream)
urls=(https://github.com/OpenMW/openmw.git https://github.com/Andiweli/OpenMW-Android.git)
revs=(f4bec41444214a7903bebd178389ca22ca13f646 07c35f1c54b1ce7b4acf7342d068dfe65131bd86)
trees=(c22927e46920fe2c2e26e8ac4272135d60eb6a76 079c6289cd1b8d2bd0b2e3c6459f2d5a77cceb01)
counts=(3700 660)
for i in 0 1; do
    path="${paths[$i]}"
    [[ "$(git ls-tree HEAD -- "$path" | cut -d' ' -f1)" == 160000 ]] || { echo "Not a gitlink: $path" >&2; exit 2; }
    [[ "$(git rev-parse "HEAD:$path")" == "${revs[$i]}" ]] || exit 2
    if [[ -d "$path" && -n "$(ls -A "$path")" ]]; then
        echo "Use a fresh clone without submodules: $path is not empty" >&2
        exit 2
    fi
    git fetch --no-tags --no-recurse-submodules --depth=1 "${urls[$i]}" "${revs[$i]}"
    [[ "$(git rev-parse FETCH_HEAD)" == "${revs[$i]}" ]] || exit 3
    [[ "$(git rev-parse "FETCH_HEAD^{tree}")" == "${trees[$i]}" ]] || exit 3
    [[ "$(git ls-tree -r --name-only FETCH_HEAD | wc -l | tr -d '[:space:]')" == "${counts[$i]}" ]] || exit 3
    if git ls-tree -r FETCH_HEAD | grep '^160000 ' >/dev/null; then
        echo "Unexpected nested submodule" >&2; exit 3
    fi
done
# Only after both upstream snapshots have been fetched and verified:
for i in 0 1; do
    path="${paths[$i]}"
    git rm --cached -- "$path"
    git read-tree --prefix="$path/" "${trees[$i]}"
done
git rm -- .gitmodules
git checkout-index --all --force
printf '0.3.1\n' > VERSION
python3 - <<'PY'
from pathlib import Path
p = Path("README.md")
s = p.read_text()
old = "## 0.3.0 — Native iOS Runtime & Cross-Platform Dependencies"
new = "## 0.3.1 — Full Source Integration & Repository Restructuring"
assert old in s
s = s.replace(old, new, 1)
s = s.replace("**Source migration:** pending; see [import instructions](docs/SOURCE_IMPORT.md).",
              "**Source migration:** complete. Both main source snapshots are tracked directly; no main-project submodules.")
s = s.replace("git clone --recurse-submodules ", "git clone ")
p.write_text(s)
PY
git add -- VERSION README.md
INDEX_TREE="$(git write-tree)"
for i in 0 1; do
    [[ "$(git rev-parse "$INDEX_TREE:${paths[$i]}")" == "${trees[$i]}" ]] || { echo "Imported tree differs: ${paths[$i]}" >&2; exit 4; }
done
[[ -f engine/openmw/AUTHORS.md && -f engine/openmw/LICENSE && -f platform/android/upstream/LICENSE ]] || exit 4
python3 scripts/verify_sources.py --index
echo "Verified 4,360 upstream blobs, with original tree IDs. Review git diff --cached --stat, commit and push."
