# Build milestones

1. Initialize submodules and run scripts/verify_sources.py.
2. Reproduce the upstream Android build with its documented NDK and toolchain. Do not claim a working APK until installation and engine boot are tested.
3. Build the upstream engine dependencies for iOS on macOS/Xcode; implement the platform-specific runtime and validate link and launch.
4. Only then unify common mobile patches and launcher behavior.

No automated builds are enabled at this stage. No game files or signing secrets belong in Git.
