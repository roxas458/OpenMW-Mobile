# iOS integration 0.3.0

The source lock includes SDL2 2.0.22, Bullet 3.25, OpenAL Soft 1.23.1, LZ4 1.9.3, Lua 5.4.7, FFmpeg 6.1, OpenSceneGraph, MyGUI 3.4.3 and the Android GL4ES candidate. Sources are fetched at exact commits. Build recipes exist for SDL, Bullet, OpenAL, LZ4, interpreted Lua and FFmpeg; none has been executed on macOS yet.

The staged engine changes select an iOS sandbox path strategy in Files::FixedPath, expose SDL_main and skip a host-only Lua allocator try_run during cross-compilation. The upstream source is unchanged during staging, whether stored as a submodule or a directly tracked source tree. The SDL/GLES probe exercises actual SDL initialization, context creation, frame presentation and background event handling. It does not run OpenMW.

OSG and MyGUI sources are pinned but not yet integrated: desktop OpenGL assumptions and static plugin registration must be resolved. OSG's legacy iPhone SDK detection must be modernized. GLES probe is not a Metal renderer or a desktop GL compatibility layer. GL4ES Android fork is only a candidate, not an iOS dependency. The engine's root CMake still selects macOS OpenGL, macOS bundle layout and Cocoa/IOKit linking; these are known blockers. Boost, ICU, font/image dependencies and the complete dependency graph still need iOS recipes. Lua 5.4 compatibility with OpenMW scripts needs testing.

See docs/BUILD.md. No signed application, IPA, device test or native engine build exists for this milestone.

## 0.4.0
The iOS path and entry changes now live in the root engine. Experimental OSG/MyGUI recipes and a guarded iOS CMake target require a real desktop GL compatibility provider. Additional support dependencies are pinned. The separate Metal compute diagnostic does not render the game. See docs/MOBILE_GRAPHICS.md for current limitations.
