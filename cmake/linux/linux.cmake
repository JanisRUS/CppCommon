set(CPPCOMMON_PLATFORM_DEPENDENCIES
    LibUUID
    LibDL
    LibRT
)

if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    include("${CMAKE_CURRENT_LIST_DIR}/gnu.cmake")
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
    include("${CMAKE_CURRENT_LIST_DIR}/clang.cmake")
else()
    message(FATAL_ERROR "Unsupported Linux compiler: ${CMAKE_CXX_COMPILER_ID}")
endif()

# @brief    Initialize Linux platform support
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

    if(CPPCOMMON_ENABLE_STACKTRACE_SYMBOLS)
        find_path(CPPCOMMON_BFD_INCLUDE_DIR
            NAMES bfd.h
            REQUIRED
        )
        find_library(CPPCOMMON_BFD_LIBRARY
            NAMES bfd
            REQUIRED
        )
        mark_as_advanced(CPPCOMMON_BFD_INCLUDE_DIR CPPCOMMON_BFD_LIBRARY)

        add_library(cppcommon-platform-bfd UNKNOWN IMPORTED)
        set_target_properties(cppcommon-platform-bfd
            PROPERTIES
                IMPORTED_LOCATION             "${CPPCOMMON_BFD_LIBRARY}"
                INTERFACE_INCLUDE_DIRECTORIES "${CPPCOMMON_BFD_INCLUDE_DIR}"
        )
    endif()
endfunction()

# @brief    Configure Linux platform settings
# @details  Populate platform settings targets with compiler options and dependencies
function(cppcommon_platform_configure_settings)
    cppcommon_platform_configure_compiler_settings()

    foreach(dependency IN LISTS CPPCOMMON_PLATFORM_DEPENDENCIES)
        target_link_libraries(cppcommon-platform-export-settings
            INTERFACE
                ${dependency}::${dependency}
        )
    endforeach()

    if(CPPCOMMON_ENABLE_STACKTRACE_SYMBOLS)
        target_compile_definitions(cppcommon-platform-global-settings
            INTERFACE
                LIBBFD_SUPPORT
        )
        target_link_libraries(cppcommon-platform-local-settings
            INTERFACE
                cppcommon-platform-bfd
        )
    endif()
endfunction()

# @brief    Create additional Linux platform targets
# @details  No additional platform targets are required
function(cppcommon_platform_create_targets)
endfunction()

# @brief    Configure Linux platform installation
# @details  Register platform settings and dependency installation rules.
#           Disable installed package consumption when BFD support is enabled
function(cppcommon_platform_install)
    cppcommon_platform_install_dependencies()

    if(CPPCOMMON_ENABLE_STACKTRACE_SYMBOLS)
        set(CPPCOMMON_PACKAGE_EXPORT_SUPPORTED OFF PARENT_SCOPE)
        message(WARNING
            "CppCommon with BFD support cannot be consumed as an installed "
            "CMake package until the stack trace backend is replaced"
        )
    endif()
endfunction()
