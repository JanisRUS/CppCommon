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
# @details  Export private settings for a static library and always install the
#               dependency discovery file, even when no packages are required
function(cppcommon_platform_install_dependencies)
    if(CPPCOMMON_EXPORT_PRIVATE_SETTINGS)
        install(
            TARGETS   cppcommon-platform-export-settings
            EXPORT    ${CPPCOMMON_PACKAGE_EXPORT_SET}
            COMPONENT "${CPPCOMMON_INSTALL_COMPONENT}"
        )
    else()
        set(CPPCOMMON_PLATFORM_DEPENDENCIES "")
    endif()

    configure_file(
        "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/dependencies.cmake.in"
        "${CMAKE_CURRENT_BINARY_DIR}/${CPPCOMMON_PACKAGE_DEPENDENCIES_FILE}"
        @ONLY
    )

    install(
        FILES       "${CMAKE_CURRENT_BINARY_DIR}/${CPPCOMMON_PACKAGE_DEPENDENCIES_FILE}"
        DESTINATION "${CPPCOMMON_PACKAGE_DIR}"
        COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
    )

    foreach(dependency IN LISTS CPPCOMMON_PLATFORM_DEPENDENCIES)
        install(
            FILES       "${CPPCOMMON_SCRIPTS_DIR}/Find${dependency}.cmake"
            DESTINATION "${CPPCOMMON_PACKAGE_DIR}/${CPPCOMMON_PACKAGE_SCRIPTS_DIR}"
            COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
        )
    endforeach()
endfunction()
