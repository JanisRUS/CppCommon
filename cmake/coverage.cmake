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

    if(MSVC OR NOT CMAKE_CXX_COMPILER_ID MATCHES "^(GNU|Clang|AppleClang)$")
        message(FATAL_ERROR "Code coverage requires GCC or Clang with a GNU-compatible frontend")
    endif()

    string(REGEX MATCH "^[0-9]+" compiler_version "${CMAKE_CXX_COMPILER_VERSION}")
    cmake_path(GET CMAKE_CXX_COMPILER PARENT_PATH compiler_dir)

    if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
        execute_process(
            COMMAND "${CMAKE_CXX_COMPILER}" -print-prog-name=gcov
            OUTPUT_VARIABLE gcov_name
            OUTPUT_STRIP_TRAILING_WHITESPACE
            COMMAND_ERROR_IS_FATAL ANY
        )

        find_program(CPPCOMMON_COVERAGE_GCOV_EXECUTABLE
            NAMES "gcov-${compiler_version}" "${gcov_name}" gcov
            HINTS "${compiler_dir}"
            REQUIRED
        )
    else()
        find_program(CPPCOMMON_COVERAGE_GCOV_EXECUTABLE
            NAMES "llvm-cov-${compiler_version}" llvm-cov
            HINTS "${compiler_dir}"
            REQUIRED
        )
    endif()

    mark_as_advanced(CPPCOMMON_COVERAGE_GCOV_EXECUTABLE)

    if(CPPCOMMON_ENABLE_CODE_COVERAGE_GCOVR)
        find_program(CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE NAMES gcovr REQUIRED)
        mark_as_advanced(CPPCOMMON_COVERAGE_GCOVR_EXECUTABLE)
    endif()
endfunction()

# @brief    Configure code coverage module settings
# @details  Enable instrumentation when at least one coverage report is requested
function(cppcommon_coverage_configure_settings)
    if(NOT CPPCOMMON_ENABLE_CODE_COVERAGE)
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
