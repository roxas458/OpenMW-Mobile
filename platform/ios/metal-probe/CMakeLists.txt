cmake_minimum_required(VERSION 3.21)
project(OpenMWMobileMetalProbe LANGUAGES OBJCXX)
if(NOT CMAKE_SYSTEM_NAME STREQUAL "iOS")
    message(FATAL_ERROR "iOS SDK required")
endif()
add_executable(OpenMWMobileMetalProbe MACOSX_BUNDLE main.mm)
target_compile_options(OpenMWMobileMetalProbe PRIVATE -fobjc-arc)
foreach(f UIKit Foundation Metal)
    find_library(FRAMEWORK_${f} ${f} REQUIRED)
    target_link_libraries(OpenMWMobileMetalProbe PRIVATE ${FRAMEWORK_${f}})
endforeach()
set_target_properties(OpenMWMobileMetalProbe PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER "org.openmwmobile.metalprobe"
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
    XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED "NO")
