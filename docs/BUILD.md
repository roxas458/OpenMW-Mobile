# Build instructions (0.4.0)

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

## 0.4.0 build changes
Android now consumes the committed local engine archive; upstream patches remain applied in the staged build. Move stale build/android aside before a new revision. For iOS: run `bash scripts/ios_dependencies.sh support`, `core`, `ffmpeg`, then `graphics` once a real iOS GL compatibility provider and additional dependencies are available. Set OPENMW_IOS_GL_INCLUDE_DIR and OPENMW_IOS_GL_LIBRARY if not using the default prefix. Run `bash scripts/ios.sh stage`, `bash scripts/ios.sh engine`, then `bash scripts/ios.sh build-engine` if configuration succeeds. `bash scripts/ios.sh metal-probe` is an unsigned independent diagnostic. `python3 scripts/audit_mobile_shaders.py` lists legacy GLSL features. See MOBILE_GRAPHICS.md for current blockers.

## 0.5.0 manual validation
Run GitHub Actions `Android experimental ARM64` or `iOS experimental ARM64` on main. The workflows are workflow_dispatch only. Android attempts the native build and then verified APK packaging; iOS attempts support, core, FFmpeg, GL4ES, OSG/MyGUI and engine compilation. Logs are retained on failure. No successful build is recorded yet. Local iOS: run `bash scripts/ios_dependencies.sh gl4es` before `graphics`. A successful unsigned application still needs device signing; an IPA is not promised.

## 0.5.1 CI fixes
Initial Android run 49149353573 failed before compilation because sdkmanager was absent. Use android-actions/setup-android to provision command-line tools before SDK package installation. Initial iOS run 49149353595 failed in libjpeg-turbo 3.0.4, whose CMakeLists uses an unquoted CMAKE_SYSTEM_PROCESSOR; set CMAKE_SYSTEM_PROCESSOR=arm64 for iOS cross-compilation. Both fixes require a new CI run; no binary has been validated.

## 0.5.2 validation fixes
Android run 49187508469 installed SDK tools successfully but failed with exit 126 executing include/download-ndk.sh. Preserve executable modes for tracked Android shell scripts and normalize staged shell modes. iOS run 49187508484 compiled JPEG for ARM64 successfully but its install script expected Release/tjbench-static while Xcode emitted Release-iphoneos/tjbench-static. Use Ninja for JPEG to avoid the inconsistent multi-config path. Move a pre-existing build/ios/deps/build/jpeg directory aside before changing generators locally. The runner starts clean. Both fixes need CI confirmation.
