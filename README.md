# OpenMW-Mobile

Independent native Android and iOS/iPadOS port of OpenMW. GPL-3.0. No Bethesda game data is distributed.

## 0.2.0 — Native Android Runtime & iOS Foundation

The Android build adapter invokes the actual upstream OpenMW 0.51.0 ARM64 native toolchain, including its SDL2, GL4ES and engine patches. The iOS foundation is a separate UIKit sandbox probe and an experimental engine configuration entry point. Neither platform has completed a build or device test yet.

```sh
git clone --recurse-submodules https://github.com/roxas458/OpenMW-Mobile.git
cd OpenMW-Mobile
python3 scripts/verify_sources.py
```

Android (Linux/WSL2): `bash scripts/android.sh native` then `bash scripts/android.sh package` when the required generated payload passes upstream checks.

iOS (macOS/Xcode): `bash scripts/ios.sh probe` or `bash scripts/ios.sh engine /absolute/path/to/ios-dependencies`.

See docs/BUILD.md for prerequisites and known blockers. No automatic builds are enabled. Upstream submodules remain immutable; see THIRD_PARTY.md and LICENSE.
