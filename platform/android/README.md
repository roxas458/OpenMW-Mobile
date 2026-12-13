# Android integration

The upstream submodule is a pinned reference port, not our APK. Audit its source layout and license notices, identify the matching NDK, engine patches, JNI/SDL entry point and Gradle app, then reproduce an arm64-v8a build before replacing branding or merging engine patches. Accept only an APK with native libraries and a verified launch on a physical Android device.
