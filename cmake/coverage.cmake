# @brief    Initialize the code coverage module
# @details  Create the local settings target for code coverage instrumentation
function(cppcommon_coverage_init)
    add_library(cppcommon-coverage-local-settings INTERFACE)
endfunction()

# @brief    Configure code coverage module settings
# @details  Enable instrumentation when at least one coverage report is requested
function(cppcommon_coverage_configure_settings)
    if(NOT CPPCOMMON_ENABLE_CODE_COVERAGE_CTEST AND
       NOT CPPCOMMON_ENABLE_CODE_COVERAGE_GCOVR)
        return()
    endif()

    target_compile_options(cppcommon-coverage-local-settings
        INTERFACE
            --coverage
            -O0
    )

    target_link_options(cppcommon-coverage-local-settings
        INTERFACE
            --coverage
    )
endfunction()

# @brief    Create code coverage module targets
# @details  Coverage report targets are not implemented yet
function(cppcommon_coverage_create_targets)
endfunction()

# @brief    Configure code coverage module installation
# @details  The coverage module does not register installation rules
function(cppcommon_coverage_install)
endfunction()
