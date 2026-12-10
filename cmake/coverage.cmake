set(CPPCOMMON_COVERAGE_DIR          "coverage")
set(CPPCOMMON_COVERAGE_CLEAN_SCRIPT "${PROJECT_BINARY_DIR}/coverage-clean.cmake")

set(CPPCOMMON_CODE_COVERAGE_ENABLED OFF)
if(CPPCOMMON_ENABLE_CODE_COVERAGE OR CPPCOMMON_ENABLE_CODE_COVERAGE_REPORT)
    set(CPPCOMMON_CODE_COVERAGE_ENABLED ON)
endif()

# @brief    Initialize the code coverage module
# @details  Create the code coverage settings targets.
#           Discover gcovr when coverage report generation is enabled
function(cppcommon_coverage_init)
    add_library(cppcommon-coverage-global-settings INTERFACE)
    add_library(cppcommon-coverage-local-settings  INTERFACE)
    add_library(cppcommon-coverage-export-settings INTERFACE)

    if(NOT CPPCOMMON_CODE_COVERAGE_ENABLED)
        return()
    endif()

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_REPORT)
        find_program(CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE NAMES gcovr REQUIRED)
        mark_as_advanced(CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE)
    endif()
endfunction()

# @brief    Configure code coverage module settings
# @details  Check toolchain support and enable instrumentation when code coverage is enabled
function(cppcommon_coverage_configure_settings)
    if(NOT CPPCOMMON_CODE_COVERAGE_ENABLED)
        return()
    endif()

    include(CheckCXXSourceCompiles)
    include(CMakePushCheckState)

    cmake_push_check_state(RESET)

    set(CMAKE_REQUIRED_FLAGS        "--coverage -O0 -fprofile-update=atomic")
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
            -fprofile-update=atomic
    )

    target_link_options(cppcommon-coverage-export-settings
        INTERFACE
            --coverage
    )
endfunction()

# @brief    Create code coverage module targets
# @details  Create the coverage cleanup target and, when enabled, the report target
function(cppcommon_coverage_create_targets)
    if(NOT CPPCOMMON_CODE_COVERAGE_ENABLED)
        return()
    endif()

    configure_file(
        "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/coverage-clean.cmake.in"
        "${CPPCOMMON_COVERAGE_CLEAN_SCRIPT}"
        @ONLY
    )

    add_custom_target(cppcommon-coverage-clean
        COMMAND "${CMAKE_COMMAND}" -P "${CPPCOMMON_COVERAGE_CLEAN_SCRIPT}"
        COMMENT "Removing CppCommon coverage data"
        VERBATIM
    )

    set_target_properties(cppcommon-coverage-clean
        PROPERTIES
            FOLDER "${CPPCOMMON_COVERAGE_DIR}"
    )

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_REPORT)
        add_custom_target(cppcommon-coverage-report
            COMMAND "${CMAKE_COMMAND}" -E make_directory
                "${PROJECT_BINARY_DIR}/${CPPCOMMON_COVERAGE_DIR}"
            COMMAND "${CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE}"
                --root "${PROJECT_SOURCE_DIR}"
                --filter "^include/"
                --filter "^source/"
                --exclude-unreachable-branches
                --exclude-noncode-lines
                --exclude-throw-branches
                --print-summary
                --html-details "${PROJECT_BINARY_DIR}/${CPPCOMMON_COVERAGE_DIR}/index.html"
                "${PROJECT_BINARY_DIR}"
            WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}"
            COMMENT "Generating CppCommon code coverage reports"
            VERBATIM
        )

        if(CPPCOMMON_ENABLE_TESTING)
            add_dependencies(cppcommon-coverage-report cppcommon-tests)
        endif()

        set_target_properties(cppcommon-coverage-report
            PROPERTIES
                FOLDER "${CPPCOMMON_COVERAGE_DIR}"
        )
    endif()
endfunction()

# @brief    Configure code coverage module installation
# @details  The coverage module does not register installation rules
function(cppcommon_coverage_install)
endfunction()
