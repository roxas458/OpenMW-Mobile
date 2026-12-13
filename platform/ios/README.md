# iOS integration

Target physical ARM64 iPhone and iPad devices. Start from engine/openmw, not a Windows binary. Build SDL2 and native dependencies for iphoneos; disable desktop-only Qt targets; audit OpenSceneGraph/OpenGL shader compatibility and evaluate a GLES translation layer versus a Metal backend. Integrate app sandbox paths, SDL lifecycle, file import and touch input. First acceptance: compile/link on macOS, produce unsigned app, sign for testing, then reach the game menu with legal user-provided data. No iOS runtime is implemented yet.
