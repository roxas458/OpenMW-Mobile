# Build instructions (0.3.2)

## Android
Use Linux x86_64 or WSL2 with Python 3.11+, CMake, GCC/G++, make, git, curl, wget, unzip, patch, gettext/envsubst, perl, autotools and build dependencies. For Gradle, JDK 17, Android SDK 35 and NDK 26.1.10909125. Upstream downloads its native NDK r26b. Gradle wrapper is 8.9, Android Gradle Plugin 8.7.2. Set ANDROID_HOME.

A normal clone contains all primary source files. Run bash scripts/android.sh prepare, bash scripts/android.sh native, and bash scripts/android.sh package. Set JOBS to adjust native compilation concurrency. Missing OMWFX assets or release SHA mismatch remain possible blockers; retain original integrity checks. Debug APK uses a distinct test suffix.

## iOS
On macOS/Xcode with CMake 3.21+, git, make and Python 3:
- bash scripts/ios_dependencies.sh fetch — checkout all nine exact source revisions.
- bash scripts/ios_dependencies.sh core — attempt static SDL2, Bullet, OpenAL, LZ4 and Lua builds.
- bash scripts/ios_dependencies.sh ffmpeg — attempt restricted static FFmpeg cross-build.
- bash scripts/ios.sh sdl-probe — attempt unsigned SDL/GLES diagnostic app.
- bash scripts/ios.sh stage — stage engine source with sandbox and SDL entry changes.
- bash scripts/ios.sh engine — experimental configuration, not a complete build.

The default prefix is build/ios/deps/prefix. OSG/MyGUI, graphics adapter, Boost, ICU and other dependencies, iOS bundle/host-tool adaptations and signing remain unresolved. No automatic builds enabled. The completed source-import workflow is archived and inactive.

## Validation
No native build, APK, IPA or device launch has been executed. Review third-party license notices and source obligations before distribution. The SDL probe is not gameplay.

## Source layout
The OpenMW source root is the repository root. Android's upstream project remains at platform/android/upstream; its superbuild still downloads the pinned OpenMW release. The iOS staging adapter archives the committed root engine files, excluding mobile platform trees and archived CI. Root CMake is the original desktop-oriented engine configuration, not a validated mobile build.
