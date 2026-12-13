# OpenMW-Mobile

Independent native Android and iOS/iPadOS port of OpenMW 0.51.0. GPL-3.0. Bethesda game assets are not included.

## 0.3.2 — Native Repository Restructuring & Source Layout

The complete OpenMW engine is now tracked at the repository root, and the complete Android port remains under platform/android/upstream. Original upstream AUTHORS.md, licenses and notices are retained. Upstream CI definitions and conflicting metadata are archived in upstream-meta/openmw, not enabled. The completed one-time import workflow is archived.

- apps/, components/, extern/, cmake/, files/: original engine and resources.
- platform/android/: native Android source and build adapter.
- platform/ios/: iOS dependencies, runtime adapters and diagnostic apps.
- scripts/, docs/: upstream and mobile development tools.
- upstream-meta/: original conflicting metadata and migration history.

```sh
git clone https://github.com/roxas458/OpenMW-Mobile.git
cd OpenMW-Mobile
python3 scripts/verify_sources.py --baseline
```

Android (Linux/WSL2): bash scripts/android.sh native; bash scripts/android.sh package. Android superbuild still uses its pinned OpenMW source.
iOS (macOS/Xcode): bash scripts/ios_dependencies.sh core; bash scripts/ios_dependencies.sh ffmpeg; bash scripts/ios.sh sdl-probe; bash scripts/ios.sh stage. The iOS adapter now stages the committed root engine.

No automatic builds or validated APK/IPA exist yet. See docs/BUILD.md and THIRD_PARTY.md.
