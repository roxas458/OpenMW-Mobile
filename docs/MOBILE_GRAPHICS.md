# Mobile graphics integration 0.4.0

Android: the root engine is archived from the committed revision, staged separately, hashed and used by the existing ExternalProject build. The original Android patch pipeline (including shader modifications) is retained. The staged Android cache is keyed to the source revision; old caches must be moved aside. The original Gradle release checksum and resource gates are unchanged, so a newly compiled library or missing generated OMWFX assets may prevent packaging.

iOS: native engine entry, path strategy, CMake platform split, app bundle and framework selection are implemented in source. OSG/MyGUI experimental build recipes require an actual iOS ARM64 desktop OpenGL compatibility library and headers. The pinned GL4ES fork supports manual/no-EGL loader options but no verified iOS build exists. Next: port and verify its loader, context and extension support against SDL/EAGL, build OSG static plugins and resolve shader differences. Directly linking raw GLES is not equivalent to desktop GL. The shader audit inventories compatibility GLSL; it does not automatically translate it. Metal diagnostic compiles a simple compute shader at runtime and checks a GPU result; it is not OpenMW rendering.

Support recipes add zlib, JPEG and FreeType. Boost, ICU, PNG, remaining transitive libraries, static OSG plugin registration and other platform code still need integration. The iOS engine build is conditional on successful configuration and dependency builds. No Xcode/NDK compile, APK/IPA or real device launch has been executed.

Commands are manual; see docs/BUILD.md. No workflows were enabled.
