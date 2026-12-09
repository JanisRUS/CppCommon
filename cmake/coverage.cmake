set(CPPCOMMON_ENABLE_CODE_COVERAGE OFF)
if(CPPCOMMON_ENABLE_CODE_COVERAGE_CTEST OR CPPCOMMON_ENABLE_CODE_COVERAGE_GCOVR)
    set(CPPCOMMON_ENABLE_CODE_COVERAGE ON)
endif()

# @brief    Initialize the code coverage module
# @details  Create the code coverage settings targets.
#           Discover required coverage tools when at least one report is enabled
function(cppcommon_coverage_init)
    add_library(cppcommon-coverage-global-settings INTERFACE)
    add_library(cppcommon-coverage-local-settings  INTERFACE)
    add_library(cppcommon-coverage-export-settings INTERFACE)

    if(NOT CPPCOMMON_ENABLE_CODE_COVERAGE)
        return()
    endif()

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_GCOVR)
        find_program(CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE NAMES gcovr REQUIRED)
        mark_as_advanced(CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE)
    endif()
endfunction()

# @brief    Configure code coverage module settings
# @details  Check toolchain support and enable instrumentation when at least one coverage report is requested
function(cppcommon_coverage_configure_settings)
    if(NOT CPPCOMMON_ENABLE_CODE_COVERAGE)
        return()
    endif()

    include(CheckCXXSourceCompiles)
    include(CMakePushCheckState)

    cmake_push_check_state(RESET)

    set(CMAKE_REQUIRED_FLAGS        "--coverage -O0")
    set(CMAKE_REQUIRED_LINK_OPTIONS "--coverage")

    check_cxx_source_compiles(
        "int main() { return 0; }"
        CPPCOMMON_COVERAGE_SUPPORTED
    )

    cmake_pop_check_state()

    if(NOT CPPCOMMON_COVERAGE_SUPPORTED)
        message(FATAL_ERROR "Code coverage is not supported by the current toolchain")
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
# @details  Register the enabled coverage report targets
function(cppcommon_coverage_create_targets)
    if(NOT CPPCOMMON_ENABLE_CODE_COVERAGE)
        return()
    endif()

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_GCOVR)
        add_custom_target(cppcommon-coverage-gcovr
            COMMAND "${CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE}"
                --root "${PROJECT_SOURCE_DIR}"
                --filter "^include/"
                --filter "^source/"
                --exclude-unreachable-branches
                --exclude-noncode-lines
                --exclude-throw-branches
                "${PROJECT_BINARY_DIR}"
            WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}"
            COMMENT "Generating CppCommon code coverage report"
            VERBATIM
        )

        set_target_properties(cppcommon-coverage-gcovr
            PROPERTIES
                FOLDER "coverage"
        )
    endif()
endfunction()

# @brief    Configure code coverage module installation
# @details  The coverage module does not register installation rules
function(cppcommon_coverage_install)
endfunction()
