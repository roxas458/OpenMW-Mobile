# Android native adapter

Pinned Andiweli/CaveBros source is staged using git archive from either the original submodule or the directly tracked tree after 0.3.1 migration. The build reuses the upstream CMake superbuild, NDK r26b, ARM64, SDL2, JNI, GL4ES and OpenMW 0.51 patches. No runtime is rewritten. Generated native assets remain under build/android.

Known blocker: the upstream tree excludes prebuilt JNI libraries and generated assets, including Android OMWFX. Its Gradle release checksum may not match a fresh native build. Preserve the gate and audit source-to-binary provenance before modifying release packaging. No APK is validated.
