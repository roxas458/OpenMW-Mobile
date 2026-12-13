cmake_minimum_required(VERSION 3.21)
project(OpenMWMobileSDLProbe LANGUAGES CXX)
if(NOT CMAKE_SYSTEM_NAME STREQUAL "iOS")
    message(FATAL_ERROR "Physical iOS toolchain required")
endif()
find_package(SDL2 CONFIG REQUIRED)
add_executable(OpenMWMobileSDLProbe MACOSX_BUNDLE main.cpp)
target_compile_features(OpenMWMobileSDLProbe PRIVATE cxx_std_17)
if(TARGET SDL2::SDL2main)
    target_link_libraries(OpenMWMobileSDLProbe PRIVATE SDL2::SDL2main)
endif()
if(TARGET SDL2::SDL2-static)
    target_link_libraries(OpenMWMobileSDLProbe PRIVATE SDL2::SDL2-static)
else()
    target_link_libraries(OpenMWMobileSDLProbe PRIVATE SDL2::SDL2)
endif()
find_library(GLES OpenGLES REQUIRED)
target_link_libraries(OpenMWMobileSDLProbe PRIVATE "${GLES}")
set_target_properties(OpenMWMobileSDLProbe PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER "org.openmwmobile.sdlprobe"
    MACOSX_BUNDLE_BUNDLE_NAME "OpenMW Mobile SDL Probe"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "0.3.0"
    MACOSX_BUNDLE_BUNDLE_VERSION "3"
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
    XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED "NO")
