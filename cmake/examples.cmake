set(CPPCOMMON_EXAMPLES_DIR               "${CMAKE_CURRENT_LIST_DIR}/../examples")
set(CPPCOMMON_EXAMPLES_TARGET_PREFIX     "cppcommon-example-")
set(CPPCOMMON_EXAMPLES_INSTALL_COMPONENT "Examples")
set(CPPCOMMON_EXAMPLES_DLL_NAME          "system_dll")

# @brief    Initialize the examples module
# @details  Create the examples settings targets and initialize the target list
function(cppcommon_examples_init)
    add_library(cppcommon-examples-global-settings INTERFACE)
    add_library(cppcommon-examples-local-settings  INTERFACE)
    add_library(cppcommon-examples-export-settings INTERFACE)

    set_property(GLOBAL PROPERTY CPPCOMMON_EXAMPLES_TARGETS "")
endfunction()

# @brief    Configure examples module settings
# @details  No additional example-specific settings are required
function(cppcommon_examples_configure_settings)
endfunction()

# @brief    Create examples module targets
# @details  Create example executables and connect the DLL fixtures used by system_dll
function(cppcommon_examples_create_targets)
    if(NOT CPPCOMMON_BUILD_EXAMPLES)
        return()
    endif()

    file(GLOB header_files "${CPPCOMMON_EXAMPLES_DIR}/*.h")
    file(GLOB inline_files "${CPPCOMMON_EXAMPLES_DIR}/*.inl")
    file(GLOB source_files "${CPPCOMMON_EXAMPLES_DIR}/*.cpp")

    if(EXISTS "${CPPCOMMON_EXAMPLES_DIR}/${CPPCOMMON_EXAMPLES_DLL_NAME}.cpp")
        cppcommon_plugins_check()
        get_property(plugin_targets GLOBAL PROPERTY CPPCOMMON_PLUGINS_TARGETS)

        set_target_properties(${plugin_targets}
            PROPERTIES
                LIBRARY_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
                RUNTIME_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
        )
    endif()

    cmake_path(GET CPPCOMMON_EXAMPLES_DIR FILENAME folder)

    foreach(source_file IN LISTS source_files)
        cmake_path(GET source_file STEM source_name)
        set(target_name "${CPPCOMMON_EXAMPLES_TARGET_PREFIX}${source_name}")

        add_executable(${target_name}
            ${header_files}
            ${inline_files}
            "${source_file}"
        )

        set_property(GLOBAL APPEND PROPERTY CPPCOMMON_EXAMPLES_TARGETS ${target_name})

        target_link_libraries(${target_name}
            PRIVATE
                cppcommon-global-settings
                cppcommon
        )

        set_target_properties(${target_name}
            PROPERTIES
                FOLDER "${folder}"
        )

        if(source_name STREQUAL "${CPPCOMMON_EXAMPLES_DLL_NAME}")
            target_link_libraries(${target_name}
                PRIVATE
                    cppcommon-plugins-local-settings
            )

            add_dependencies(${target_name} ${plugin_targets})
        endif()
    endforeach()
endfunction()

# @brief    Configure examples module installation
# @details  Register the created example targets in the Examples component
function(cppcommon_examples_install)
    get_property(targets GLOBAL PROPERTY CPPCOMMON_EXAMPLES_TARGETS)

    if(NOT targets)
        return()
    endif()

    install(
        TARGETS ${targets}
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        COMPONENT "${CPPCOMMON_EXAMPLES_INSTALL_COMPONENT}"
    )

    if(MSVC)
        foreach(target_name IN LISTS targets)
            install(
                FILES       "$<TARGET_PDB_FILE:${target_name}>"
                DESTINATION "${CMAKE_INSTALL_BINDIR}"
                COMPONENT   "${CPPCOMMON_EXAMPLES_INSTALL_COMPONENT}"
                OPTIONAL
            )
        endforeach()
    endif()
endfunction()
