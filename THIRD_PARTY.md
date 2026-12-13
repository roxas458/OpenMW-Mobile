# Third-party sources

- OpenMW contributors: https://github.com/OpenMW/openmw — GPL-3.0; revision f4bec41444214a7903bebd178389ca22ca13f646 (openmw-0.51.0).
- Andiweli, CaveBros and upstream contributors: https://github.com/Andiweli/OpenMW-Android — GPL-3.0 repository; revision 07c35f1c54b1ce7b4acf7342d068dfe65131bd86. Retain all original notices and audit individual dependencies before distribution.

The source repositories retain their original histories and licenses. No third-party iOS implementation is copied. The public OpenMWiOS repository was reviewed as a reference only; its available tree and licensing are insufficient for reuse. Game assets are not included.

## iOS dependency source lock (0.3.0)

See `platform/ios/dependencies/sources.tsv` for exact original repositories and revisions. SDL, Bullet, OpenAL Soft, LZ4, Lua, FFmpeg, OpenSceneGraph, MyGUI and GL4ES remain third-party projects; their authorship and per-source license terms are preserved in their fetched repositories. Review the licenses, static-link obligations and source distribution requirements before shipping binaries. No third-party code is represented as original OpenMW-Mobile code.

## Source snapshot provenance (0.3.1 migration)

- OpenMW: tree `c22927e46920fe2c2e26e8ac4272135d60eb6a76` (3,700 tracked blobs), original `AUTHORS.md` and `LICENSE` retained.
- Android: tree `079c6289cd1b8d2bd0b2e3c6459f2d5a77cceb01` (660 tracked blobs), original license and notices retained.

The planned import records source snapshots, not their historical commits. OpenMW-Mobile commit authorship identifies the maintainer's import and downstream work only; upstream authors remain credited in the original files and repositories. Additional dependencies are pinned separately.

## Root layout (0.3.2)
The complete OpenMW snapshot is relocated to the root. Original README, ignore rules and CI metadata are under `upstream-meta/openmw/`; original `AUTHORS.md`, `LICENSE`, `CONTRIBUTING.md` and `CHANGELOG.md` are at the root. The Android snapshot is unchanged at `platform/android/upstream`. The original engine and Android tree hashes remain documented above. Imported authorship is not reassigned.

## 0.4.0
Added pinned source references for zlib, libjpeg-turbo and FreeType in the iOS dependency lock. Original notices and per-library licensing remain applicable. The Android superbuild is modified to accept the local OpenMW source archive; original source and attribution are retained.

## 0.5.0
Pinned libpng source added. GL4ES remains the original third-party implementation with static iOS build settings; original licenses and notices apply.
