# iOS integration

The UIKit probe implements application startup and sandbox directory creation for config, saves, data and logs. It is not OpenMW gameplay. The separate engine configuration script targets physical ARM64 iOS 15+ using Xcode, disables desktop tools and opts out of LuaJIT.

Pending: build iOS-compatible SDL2, OpenSceneGraph, MyGUI, Bullet, Boost, FFmpeg, OpenAL, ICU and remaining dependencies; port renderer and lifecycle; link actual OpenMW; sign and test on device. No iOS engine or IPA has been built.
