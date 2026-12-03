set(CPPCOMMON_PLATFORM_DEPENDENCIES LibUUID LibDL LibRT)

if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    include("${CMAKE_CURRENT_LIST_DIR}/gnu.cmake")
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
    include("${CMAKE_CURRENT_LIST_DIR}/clang.cmake")
else()
    message(FATAL_ERROR "Unsupported Linux compiler: ${CMAKE_CXX_COMPILER_ID}")
endif()

# @brief    Initialize Linux platform support
# @details  Discover Linux system libraries and create platform settings targets
function(cppcommon_platform_init)
    add_library(cppcommon-platform-global-settings INTERFACE)
    add_library(cppcommon-platform-local-settings  INTERFACE)
    add_library(cppcommon-platform-export-settings INTERFACE)

    foreach(dependency IN LISTS CPPCOMMON_PLATFORM_DEPENDENCIES)
        find_package(${dependency} REQUIRED)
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

    target_compile_definitions(cppcommon-platform-global-settings
        INTERFACE
            LIBUUID_SUPPORT
            LIBDL_SUPPORT
            LIBRT_SUPPORT
    )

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
# @details  Export platform settings and dependency discovery for a static library
function(cppcommon_platform_install)
    if(CPPCOMMON_EXPORT_PRIVATE_SETTINGS)
        install(
            TARGETS   cppcommon-platform-export-settings
            EXPORT    CppCommonTargets
            COMPONENT "${CPPCOMMON_INSTALL_COMPONENT}"
        )

        configure_file(
            "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/dependencies.cmake.in"
            "${CMAKE_CURRENT_BINARY_DIR}/CppCommonPlatformDependencies.cmake"
            @ONLY
        )

        install(
            FILES       "${CMAKE_CURRENT_BINARY_DIR}/CppCommonPlatformDependencies.cmake"
            DESTINATION "${CPPCOMMON_PACKAGE_DIR}"
            COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
        )

        foreach(dependency IN LISTS CPPCOMMON_PLATFORM_DEPENDENCIES)
            install(
                FILES       "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/../scripts/Find${dependency}.cmake"
                DESTINATION "${CPPCOMMON_PACKAGE_DIR}/scripts"
                COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
            )
        endforeach()

        set(CPPCOMMON_PACKAGE_HAS_PLATFORM_DEPENDENCIES ON PARENT_SCOPE)
    endif()

    if(CPPCOMMON_ENABLE_STACKTRACE_SYMBOLS)
        message(WARNING
            "Installed static CppCommon with BFD support requires separate "
            "validation of BFD transitive link dependencies"
        )
    endif()
endfunction()
