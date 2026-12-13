# OpenMW-Mobile

Independent native Android and iOS/iPadOS port of OpenMW 0.51.0. GPL-3.0. No Bethesda game data is distributed.

**Source migration:** complete. Both main source snapshots are tracked directly; no main-project submodules.

## 0.3.1 — Full Source Integration & Repository Restructuring

Pinned iOS dependency sources and initial cross-build recipes, SDL/GLES diagnostic app, and staged engine patches for the iOS sandbox and entry point. The Android native build adapter remains unchanged. This is not a playable release; neither platform has a verified build.

```sh
git clone https://github.com/roxas458/OpenMW-Mobile.git
cd OpenMW-Mobile
python3 scripts/verify_sources.py
```

Android (Linux/WSL2): bash scripts/android.sh native, then bash scripts/android.sh package when the generated payload passes upstream checks.

iOS (macOS/Xcode): bash scripts/ios_dependencies.sh core; bash scripts/ios_dependencies.sh ffmpeg; bash scripts/ios.sh sdl-probe; bash scripts/ios.sh stage. Engine configuration remains experimental pending the graphics adapter and remaining dependencies.

See docs/BUILD.md and platform/ios/README.md. No automatic builds are enabled. The two main source trees will be tracked directly after migration; see THIRD_PARTY.md and LICENSE.
