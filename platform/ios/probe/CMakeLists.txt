cmake_minimum_required(VERSION 3.21)
project(OpenMWMobileProbe LANGUAGES OBJCXX)
if(NOT CMAKE_SYSTEM_NAME STREQUAL "iOS")
    message(FATAL_ERROR "Configure with CMAKE_SYSTEM_NAME=iOS")
endif()
add_executable(OpenMWMobileProbe MACOSX_BUNDLE main.mm)
target_compile_options(OpenMWMobileProbe PRIVATE -fobjc-arc)
find_library(UIKIT UIKit REQUIRED)
find_library(FOUNDATION Foundation REQUIRED)
target_link_libraries(OpenMWMobileProbe PRIVATE ${UIKIT} ${FOUNDATION})
set_target_properties(OpenMWMobileProbe PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER "org.openmwmobile.probe"
    MACOSX_BUNDLE_BUNDLE_NAME "OpenMW Mobile Probe"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "0.2.0"
    MACOSX_BUNDLE_BUNDLE_VERSION "2"
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
    XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED "NO")
