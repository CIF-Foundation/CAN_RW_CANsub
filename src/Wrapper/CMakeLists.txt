cmake_minimum_required(VERSION 3.16)

project(cansub_lv_wrapper LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

file(READ "${CMAKE_CURRENT_SOURCE_DIR}/VERSION" CANSUB_LV_VERSION)
string(STRIP "${CANSUB_LV_VERSION}" CANSUB_LV_VERSION)
if(NOT CANSUB_LV_VERSION MATCHES "^([0-9]+)\\.([0-9]+)\\.([0-9]+)\\.([0-9]+)$")
    message(FATAL_ERROR "src/Wrapper/VERSION must be major.minor.patch.build, got '${CANSUB_LV_VERSION}'")
endif()
set(CANSUB_LV_VERSION_MAJOR "${CMAKE_MATCH_1}")
set(CANSUB_LV_VERSION_MINOR "${CMAKE_MATCH_2}")
set(CANSUB_LV_VERSION_PATCH "${CMAKE_MATCH_3}")
set(CANSUB_LV_VERSION_BUILD "${CMAKE_MATCH_4}")
math(EXPR CANSUB_LV_VERSION_PACKED
    "(${CANSUB_LV_VERSION_MAJOR} << 24) | (${CANSUB_LV_VERSION_MINOR} << 16) | (${CANSUB_LV_VERSION_PATCH} << 8) | ${CANSUB_LV_VERSION_BUILD}")

add_library(cansub_lv_wrapper SHARED
    src/cansub_lv.cpp
)

target_include_directories(cansub_lv_wrapper
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
)

target_compile_definitions(cansub_lv_wrapper PRIVATE
    CANSUB_LV_BUILD
    CANSUB_LV_VERSION_PACKED=${CANSUB_LV_VERSION_PACKED}
)

set_target_properties(cansub_lv_wrapper PROPERTIES
    CXX_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN ON
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
    ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib"
)

if(WIN32)
    # cansub_lv_wrapper-1.0.0.0.dll. The installers do not package this placeholder.
    set_target_properties(cansub_lv_wrapper PROPERTIES
        OUTPUT_NAME "cansub_lv_wrapper-${CANSUB_LV_VERSION}"
    )
else()
    # libcansub_lv_wrapper.so.1.0.0.0. The installers do not package this placeholder.
    set_target_properties(cansub_lv_wrapper PROPERTIES
        VERSION "${CANSUB_LV_VERSION}"
        SOVERSION "${CANSUB_LV_VERSION}"
    )
endif()

if(MSVC)
    target_compile_options(cansub_lv_wrapper PRIVATE /W4)
else()
    target_compile_options(cansub_lv_wrapper PRIVATE -Wall -Wextra -fPIC)
    set_target_properties(cansub_lv_wrapper PROPERTIES POSITION_INDEPENDENT_CODE ON)
endif()

# Keep single-config and multi-config generators writing the DLL/.so to build/bin.
foreach(config DEBUG RELEASE RELWITHDEBINFO MINSIZEREL)
    string(TOUPPER "${config}" config_upper)
    set_target_properties(cansub_lv_wrapper PROPERTIES
        "RUNTIME_OUTPUT_DIRECTORY_${config_upper}" "${CMAKE_BINARY_DIR}/bin"
        "LIBRARY_OUTPUT_DIRECTORY_${config_upper}" "${CMAKE_BINARY_DIR}/bin"
        "ARCHIVE_OUTPUT_DIRECTORY_${config_upper}" "${CMAKE_BINARY_DIR}/lib"
    )
endforeach()

add_executable(cansub_lv_smoke tests/smoke.cpp)
target_link_libraries(cansub_lv_smoke PRIVATE cansub_lv_wrapper)
set_target_properties(cansub_lv_smoke PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
)
foreach(config DEBUG RELEASE RELWITHDEBINFO MINSIZEREL)
    string(TOUPPER "${config}" config_upper)
    set_target_properties(cansub_lv_smoke PROPERTIES
        "RUNTIME_OUTPUT_DIRECTORY_${config_upper}" "${CMAKE_BINARY_DIR}/bin"
    )
endforeach()
if(UNIX)
    set_target_properties(cansub_lv_smoke PROPERTIES
        BUILD_RPATH "$ORIGIN"
        INSTALL_RPATH "$ORIGIN"
    )
endif()
