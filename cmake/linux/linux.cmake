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

    if(NOT TARGET PkgConfig::LibUUID)
        find_package(PkgConfig REQUIRED)
        pkg_check_modules(LibUUID REQUIRED IMPORTED_TARGET uuid)
    endif()

    find_library(CPPCOMMON_RT_LIBRARY
        NAMES rt
        REQUIRED
    )
    mark_as_advanced(CPPCOMMON_RT_LIBRARY)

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

    target_link_libraries(cppcommon-platform-export-settings
        INTERFACE
            PkgConfig::LibUUID
            ${CMAKE_DL_LIBS}
            rt
    )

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

        install(
            FILES       "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/dependencies.cmake"
            DESTINATION "${CPPCOMMON_PACKAGE_DIR}"
            RENAME      CppCommonPlatformDependencies.cmake
            COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
        )

        set(CPPCOMMON_PACKAGE_HAS_PLATFORM_DEPENDENCIES ON PARENT_SCOPE)
    endif()

    if(CPPCOMMON_ENABLE_STACKTRACE_SYMBOLS)
        message(WARNING
            "Installed static CppCommon with BFD support requires separate "
            "validation of BFD transitive link dependencies"
        )
    endif()
endfunction()
