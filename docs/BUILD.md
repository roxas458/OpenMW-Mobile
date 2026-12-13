# Build instructions (0.2.0)

## Android
Use Linux x86_64 or WSL2 with Python 3.11+, CMake, GCC/G++, make, git, curl, wget, unzip, patch, gettext/envsubst, perl, autotools and build dependencies. For Gradle, JDK 17, Android SDK 35 and NDK 26.1.10909125. Upstream downloads its native NDK r26b. Gradle wrapper is 8.9, Android Gradle Plugin 8.7.2. Set ANDROID_HOME to the SDK path.

Run git submodule update --init --recursive, then bash scripts/android.sh prepare, bash scripts/android.sh native, and bash scripts/android.sh package. Set JOBS to adjust native compilation concurrency.

Native compilation uses upstream patches and downloads dependencies. Review their licenses and hashes before redistribution. The ARM64 ELF check and original Gradle payload checks must pass. Missing OMWFX assets or a release SHA mismatch are known potential blockers. Do not copy arbitrary binaries or disable integrity checks. Debug APK uses a distinct test suffix, not a production release.

## iOS
On macOS with Xcode and CMake 3.21+, run bash scripts/ios.sh probe. This builds an unsigned diagnostic app only. For the actual engine, prepare an iOS ARM64 dependency prefix and run bash scripts/ios.sh engine /absolute/prefix to attempt configuration. This is not a complete engine build. Device signing and renderer integration remain open.

## Validation
No native build, APK, IPA or device launch has been executed in this milestone. No automated workflow is enabled.
