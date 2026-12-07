set(CPPCOMMON_PLATFORM_DEPENDENCIES "")

if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    include("${CMAKE_CURRENT_LIST_DIR}/gnu.cmake")
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
    include("${CMAKE_CURRENT_LIST_DIR}/clang.cmake")
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "AppleClang")
    include("${CMAKE_CURRENT_LIST_DIR}/appleclang.cmake")
else()
    message(FATAL_ERROR "Unsupported macOS compiler: ${CMAKE_CXX_COMPILER_ID}")
endif()

# @brief    Initialize macOS platform support
# @details  Create platform settings targets and discover required platform dependencies
function(cppcommon_platform_init)
    add_library(cppcommon-platform-global-settings INTERFACE)
    add_library(cppcommon-platform-local-settings  INTERFACE)
    add_library(cppcommon-platform-export-settings INTERFACE)

    foreach(dependency IN LISTS CPPCOMMON_PLATFORM_DEPENDENCIES)
        if(NOT TARGET ${dependency}::${dependency})
            find_package(${dependency} REQUIRED)
        endif()
    endforeach()
endfunction()

# @brief    Configure macOS platform settings
# @details  Populate platform settings targets with compiler options and dependencies
function(cppcommon_platform_configure_settings)
    cppcommon_platform_configure_compiler_settings()

    foreach(dependency IN LISTS CPPCOMMON_PLATFORM_DEPENDENCIES)
        target_link_libraries(cppcommon-platform-export-settings
            INTERFACE
                ${dependency}::${dependency}
        )
    endforeach()
endfunction()

# @brief    Create additional macOS platform targets
# @details  No additional platform targets are required
function(cppcommon_platform_create_targets)
endfunction()

# @brief    Configure macOS platform installation
# @details  Register platform settings and dependency installation rules
function(cppcommon_platform_install)
    cppcommon_platform_install_dependencies()
endfunction()
