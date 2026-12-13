cmake_minimum_required(VERSION 3.21)
project(OpenMWMobileLua LANGUAGES C)
if(NOT IS_DIRECTORY "${LUA_SOURCE_DIR}")
    message(FATAL_ERROR "LUA_SOURCE_DIR must point to the pinned Lua source")
endif()
file(GLOB lua_sources CONFIGURE_DEPENDS "${LUA_SOURCE_DIR}/*.c")
list(FILTER lua_sources EXCLUDE REGEX "/(lua|luac|onelua|ltests)\\.c$")
add_library(lua STATIC ${lua_sources})
target_include_directories(lua PUBLIC "${LUA_SOURCE_DIR}")
set_target_properties(lua PROPERTIES C_STANDARD 99 POSITION_INDEPENDENT_CODE ON)
install(TARGETS lua ARCHIVE DESTINATION lib)
install(FILES "${LUA_SOURCE_DIR}/lua.h" "${LUA_SOURCE_DIR}/luaconf.h"
              "${LUA_SOURCE_DIR}/lauxlib.h" "${LUA_SOURCE_DIR}/lualib.h"
        DESTINATION include)
