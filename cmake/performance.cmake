set(CPPCOMMON_PERFORMANCE_DIR               "${CMAKE_CURRENT_LIST_DIR}/../performance")
set(CPPCOMMON_PERFORMANCE_TARGET_PREFIX     "cppcommon-performance-")
set(CPPCOMMON_PERFORMANCE_INSTALL_COMPONENT "Performance")

# @brief    Initialize the performance module
# @details  Create the performance settings targets and initialize the target list
function(cppcommon_performance_init)
    add_library(cppcommon-performance-global-settings INTERFACE)
    add_library(cppcommon-performance-local-settings  INTERFACE)
    add_library(cppcommon-performance-export-settings INTERFACE)

    set_property(GLOBAL PROPERTY CPPCOMMON_PERFORMANCE_TARGETS "")
endfunction()

# @brief    Configure performance module settings
# @details  No additional performance-specific settings are required
function(cppcommon_performance_configure_settings)
endfunction()

# @brief    Create performance module targets
# @details  Create performance benchmark executables
function(cppcommon_performance_create_targets)
    if(NOT CPPCOMMON_ENABLE_PERFORMANCE)
        return()
    endif()

    file(GLOB header_files "${CPPCOMMON_PERFORMANCE_DIR}/*.h")
    file(GLOB inline_files "${CPPCOMMON_PERFORMANCE_DIR}/*.inl")
    file(GLOB source_files "${CPPCOMMON_PERFORMANCE_DIR}/*.cpp")

    cmake_path(GET CPPCOMMON_PERFORMANCE_DIR FILENAME folder)

    foreach(source_file IN LISTS source_files)
        cmake_path(GET source_file STEM source_name)
        set(target_name "${CPPCOMMON_PERFORMANCE_TARGET_PREFIX}${source_name}")

        add_executable(${target_name}
            ${header_files}
            ${inline_files}
            "${source_file}"
        )

        set_property(GLOBAL APPEND PROPERTY CPPCOMMON_PERFORMANCE_TARGETS ${target_name})

        target_link_libraries(${target_name}
            PRIVATE
                cppcommon-global-settings
                cppcommon
                cppbenchmark
        )

        set_target_properties(${target_name}
            PROPERTIES
                FOLDER "${folder}"
        )
    endforeach()
endfunction()

# @brief    Configure performance module installation
# @details  Register the created benchmark targets in the Performance component
function(cppcommon_performance_install)
    get_property(targets GLOBAL PROPERTY CPPCOMMON_PERFORMANCE_TARGETS)

    if(NOT targets)
        return()
    endif()

    install(
        TARGETS ${targets}
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        COMPONENT "${CPPCOMMON_PERFORMANCE_INSTALL_COMPONENT}"
    )

    if(MSVC)
        foreach(target_name IN LISTS targets)
            install(
                FILES       "$<TARGET_PDB_FILE:${target_name}>"
                DESTINATION "${CMAKE_INSTALL_BINDIR}"
                COMPONENT   "${CPPCOMMON_PERFORMANCE_INSTALL_COMPONENT}"
                OPTIONAL
            )
        endforeach()
    endif()
endfunction()
