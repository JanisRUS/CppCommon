set(CPPCOMMON_CODE_COVERAGE_ENABLED OFF)
if(CPPCOMMON_ENABLE_CODE_COVERAGE OR
   CPPCOMMON_ENABLE_CODE_COVERAGE_CTEST OR
   CPPCOMMON_ENABLE_CODE_COVERAGE_GCOVR)
    set(CPPCOMMON_CODE_COVERAGE_ENABLED ON)
endif()

# @brief    Initialize the code coverage module
# @details  Create the code coverage settings targets.
#           Discover required coverage tools when code coverage is enabled
function(cppcommon_coverage_init)
    add_library(cppcommon-coverage-global-settings INTERFACE)
    add_library(cppcommon-coverage-local-settings  INTERFACE)
    add_library(cppcommon-coverage-export-settings INTERFACE)

    if(NOT CPPCOMMON_CODE_COVERAGE_ENABLED)
        return()
    endif()

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_GCOVR)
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

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_CTEST)
        set(COVERAGE_EXTRA_FLAGS "-l -p")
        include(CTest)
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
# @details  Register the coverage cleanup and enabled report targets
function(cppcommon_coverage_create_targets)
    if(NOT CPPCOMMON_CODE_COVERAGE_ENABLED)
        return()
    endif()

    configure_file(
        "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/coverage-clean.cmake.in"
        "${PROJECT_BINARY_DIR}/coverage-clean.cmake"
        @ONLY
    )

    add_custom_target(cppcommon-coverage-clean
        COMMAND "${CMAKE_COMMAND}" -P "${PROJECT_BINARY_DIR}/coverage-clean.cmake"
        COMMENT "Removing CppCommon coverage data"
        VERBATIM
    )

    set_target_properties(cppcommon-coverage-clean
        PROPERTIES
            FOLDER "coverage"
    )

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_CTEST)
        add_custom_target(cppcommon-coverage-ctest
            COMMAND "${CMAKE_CTEST_COMMAND}" -T Coverage
            WORKING_DIRECTORY "${PROJECT_BINARY_DIR}"
            COMMENT "Generating CppCommon code coverage report"
            VERBATIM
        )

        if(CPPCOMMON_ENABLE_TESTING)
            add_dependencies(cppcommon-coverage-ctest cppcommon-tests)
        endif()

        set_target_properties(cppcommon-coverage-ctest
            PROPERTIES
                FOLDER "coverage"
        )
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

        if(CPPCOMMON_ENABLE_TESTING)
            add_dependencies(cppcommon-coverage-gcovr cppcommon-tests)
        endif()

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
