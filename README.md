# OpenMW-Mobile

Independent native Android and iOS/iPadOS port of OpenMW. Version 0.1.0 is a source-integration milestone, not a playable release.

## Get the source

```sh
git clone --recurse-submodules https://github.com/roxas458/OpenMW-Mobile.git
cd OpenMW-Mobile
python3 scripts/verify_sources.py
```

For an existing clone, run `git submodule update --init --recursive`.

- `engine/openmw`: unmodified upstream OpenMW 0.51.0.
- `platform/android/upstream`: pinned Android reference port (Andiweli / CaveBros).
- `platform/ios`: independent iOS integration plan.
- `scripts/verify_sources.py`: checks actual source checkout and pinned revisions.

The Android port is a candidate base, not yet integrated with our own engine build. iOS requires a native ARM64 dependency build, renderer compatibility and app lifecycle work. No APK or IPA has been built. Manual source validation is provided; automatic builds are not enabled.

Morrowind game data must be supplied by the user. This project is not affiliated with Bethesda or the official OpenMW team. See LICENSE and THIRD_PARTY.md.
