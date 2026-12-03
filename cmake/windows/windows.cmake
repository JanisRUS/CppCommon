set(CPPCOMMON_PLATFORM_DEPENDENCIES RPC Userenv)

if(CPPCOMMON_ENABLE_STACKTRACE_SYMBOLS)
    list(APPEND CPPCOMMON_PLATFORM_DEPENDENCIES DbgHelp)
endif()

if(CYGWIN)
    if(NOT CMAKE_CXX_COMPILER_ID MATCHES "^(GNU|Clang)$")
        message(FATAL_ERROR "Unsupported Cygwin compiler: ${CMAKE_CXX_COMPILER_ID}")
    endif()
    include("${CMAKE_CURRENT_LIST_DIR}/cygwin.cmake")
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    include("${CMAKE_CURRENT_LIST_DIR}/gnu.cmake")
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
    include("${CMAKE_CURRENT_LIST_DIR}/clang.cmake")
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "MSVC")
    include("${CMAKE_CURRENT_LIST_DIR}/msvc.cmake")
else()
    message(FATAL_ERROR "Unsupported Windows compiler: ${CMAKE_CXX_COMPILER_ID}")
endif()

# @brief    Initialize Windows platform support
# @details  Create platform settings targets and discover enabled optional dependencies
function(cppcommon_platform_init)
    add_library(cppcommon-platform-global-settings INTERFACE)
    add_library(cppcommon-platform-local-settings  INTERFACE)
    add_library(cppcommon-platform-export-settings INTERFACE)

    foreach(dependency IN LISTS CPPCOMMON_PLATFORM_DEPENDENCIES)
        find_package(${dependency} REQUIRED)
    endforeach()
endfunction()

# @brief    Configure Windows platform settings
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

# @brief    Create additional Windows platform targets
# @details  No additional platform targets are required
function(cppcommon_platform_create_targets)
endfunction()

# @brief    Configure Windows platform installation
# @details  Export platform settings when required by the installed static library
function(cppcommon_platform_install)
    if(CPPCOMMON_EXPORT_PRIVATE_SETTINGS)
        cppcommon_platform_install_dependencies()
        set(CPPCOMMON_PACKAGE_HAS_PLATFORM_DEPENDENCIES ON PARENT_SCOPE)
    endif()
endfunction()
