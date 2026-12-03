set(CPPCOMMON_PLATFORM_DIR "${CMAKE_CURRENT_LIST_DIR}")

if(CMAKE_SYSTEM_NAME STREQUAL "Windows" OR CMAKE_SYSTEM_NAME STREQUAL "CYGWIN")
    include("${CMAKE_CURRENT_LIST_DIR}/windows/windows.cmake")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    include("${CMAKE_CURRENT_LIST_DIR}/macos/macos.cmake")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    include("${CMAKE_CURRENT_LIST_DIR}/linux/linux.cmake")
else()
    message(FATAL_ERROR "Unsupported platform: ${CMAKE_SYSTEM_NAME}")
endif()

# @brief    Install platform dependency discovery files and settings
# @details  Register static library requirements in the Core component.
#           Propagate the dependency flag from the platform install function
macro(cppcommon_platform_install_dependencies)
    if(CPPCOMMON_EXPORT_PRIVATE_SETTINGS)
        install(
            TARGETS   cppcommon-platform-export-settings
            EXPORT    CppCommonTargets
            COMPONENT "${CPPCOMMON_INSTALL_COMPONENT}"
        )

        if(NOT "${CPPCOMMON_PLATFORM_DEPENDENCIES}" STREQUAL "")
            configure_file(
                "${CPPCOMMON_PLATFORM_DIR}/dependencies.cmake.in"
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
                    FILES       "${CPPCOMMON_PLATFORM_DIR}/scripts/Find${dependency}.cmake"
                    DESTINATION "${CPPCOMMON_PACKAGE_DIR}/scripts"
                    COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
                )
            endforeach()

            set(CPPCOMMON_PACKAGE_HAS_PLATFORM_DEPENDENCIES ON PARENT_SCOPE)
        endif()
    endif()
endmacro()
