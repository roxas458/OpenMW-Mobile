# OpenMW-Mobile

Independent native Android and iOS/iPadOS port of OpenMW 0.51.0. GPL-3.0. Original game assets are not included.

## 0.5.0 — Native Graphics Compatibility & Engine Compilation

Experimental iOS GL4ES static build recipe, SDL/EAGL context initialization, drawable-size correction, additional PNG dependency, and manually dispatched Android/iOS build workflows. Android still applies the existing mobile shader patch chain to our local engine snapshot. iOS GLSL/OSG compatibility is not verified. Metal remains a separate diagnostic.

Run the Android or iOS experimental workflow from GitHub Actions. Logs are retained; APK or unsigned iOS application artifacts are uploaded only on successful builds. No automatic builds are enabled. No successful native build or device launch is claimed. See docs/MOBILE_GRAPHICS.md and docs/BUILD.md for blockers.

Original author lists and licenses are retained. See AUTHORS.md, LICENSE and THIRD_PARTY.md.
