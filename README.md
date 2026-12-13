# OpenMW-Mobile

Independent native Android and iOS/iPadOS port of OpenMW 0.51.0. GPL-3.0. Original game assets are not included.

## 0.4.0 — Mobile Graphics & Full Engine Integration (development milestone)

Android's native superbuild now accepts a hash-checked archive of the local root OpenMW source and applies the existing Android patches. iOS path selection and SDL entry are integrated directly into the engine; iOS CMake has a separate bundle target and an explicit desktop GL compatibility provider requirement. Initial OSG/MyGUI and supporting dependency recipes, shader audit and independent Metal compute diagnostic are included.

No native compilation or device test is confirmed. GL4ES is not yet ported to iOS, Metal is not an engine backend, and remaining dependency/renderer work is required. Existing Android release payload integrity checks remain in force.

See [build instructions](docs/BUILD.md) and [graphics integration status](docs/MOBILE_GRAPHICS.md). No automatic workflows are enabled. See AUTHORS.md, LICENSE and THIRD_PARTY.md for attribution.
