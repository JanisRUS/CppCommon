#
# Common project settings
#

cmake_minimum_required(VERSION 3.20)
project(cppcommon)

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

set(CMAKE_CXX_STANDARD   23)
set(CMAKE_CXX_EXTENSIONS ON)

if(CMAKE_SOURCE_DIR STREQUAL PROJECT_SOURCE_DIR)
    set(CPPCOMMON_MASTER_PROJECT ON)
else()
    set(CPPCOMMON_MASTER_PROJECT OFF)
endif()

#
# Common project options
#

option(CPPCOMMON_ENABLE_TESTING              "Enable tests"                              OFF)
option(CPPCOMMON_ENABLE_EXAMPLES             "Enable examples"                           OFF)
option(CPPCOMMON_ENABLE_PERFORMANCE          "Enable performance benchmarks"             OFF)
option(CPPCOMMON_ENABLE_STACKTRACE_SYMBOLS   "Enable extended stack trace symbolization" OFF)
option(CPPCOMMON_ENABLE_DOCS                 "Enable documentation generation"           OFF)
option(CPPCOMMON_ENABLE_CODE_COVERAGE        "Enable code coverage instrumentation"      OFF)
option(CPPCOMMON_ENABLE_CODE_COVERAGE_REPORT "Enable code coverage report"               OFF)
option(CPPCOMMON_ENABLE_INSTALL              "Enable installation"                       ${CPPCOMMON_MASTER_PROJECT})

#
# Common project constants
#

set(CPPCOMMON_INCLUDE_DIR "${CMAKE_CURRENT_LIST_DIR}/include")
set(CPPCOMMON_SOURCE_DIR  "${CMAKE_CURRENT_LIST_DIR}/source")
set(CPPCOMMON_SCRIPTS_DIR "${CMAKE_CURRENT_LIST_DIR}/cmake/scripts")
set(CPPCOMMON_DOCS_DIR    "${CMAKE_CURRENT_LIST_DIR}/docs")

set(CPPCOMMON_INSTALL_COMPONENT         "Core")
set(CPPCOMMON_PACKAGE_DIR               "${CMAKE_INSTALL_LIBDIR}/cmake/CppCommon")
set(CPPCOMMON_PACKAGE_SCRIPTS_DIR       "scripts")
set(CPPCOMMON_PACKAGE_EXPORT_SET        "CppCommonTargets")
set(CPPCOMMON_PACKAGE_CONFIG_FILE       "CppCommonConfig.cmake")
set(CPPCOMMON_PACKAGE_TARGETS_FILE      "${CPPCOMMON_PACKAGE_EXPORT_SET}.cmake")
set(CPPCOMMON_PACKAGE_DEPENDENCIES_FILE "CppCommonPlatformDependencies.cmake")

#
# Modules connection
#

list(PREPEND CMAKE_MODULE_PATH "${CPPCOMMON_SCRIPTS_DIR}")

include(cmake/platform.cmake)
include(cmake/plugins.cmake)
include(cmake/tests.cmake)
include(cmake/examples.cmake)
include(cmake/performance.cmake)
include(cmake/coverage.cmake)

#
# Modules initialization
#

add_library(cppcommon-global-settings INTERFACE)
add_library(cppcommon-export-settings INTERFACE)

if(NOT TARGET Threads::Threads)
    set(THREADS_PREFER_PTHREAD_FLAG ON)
    find_package(Threads REQUIRED)
endif()

if(NOT TARGET fmt::fmt)
    find_package(fmt CONFIG REQUIRED)
endif()

cppcommon_platform_init()
cppcommon_tests_init()
cppcommon_examples_init()
cppcommon_performance_init()
cppcommon_coverage_init()

target_link_libraries(cppcommon-global-settings
    INTERFACE
        cppcommon-platform-global-settings
        cppcommon-tests-global-settings
        cppcommon-examples-global-settings
        cppcommon-performance-global-settings
        cppcommon-coverage-global-settings
)

target_link_libraries(cppcommon-export-settings
    INTERFACE
        cppcommon-platform-export-settings
        cppcommon-tests-export-settings
        cppcommon-examples-export-settings
        cppcommon-performance-export-settings
        cppcommon-coverage-export-settings
)

#
# Settings configuration
#

cppcommon_platform_configure_settings()
cppcommon_tests_configure_settings()
cppcommon_examples_configure_settings()
cppcommon_performance_configure_settings()
cppcommon_coverage_configure_settings()

#
# Targets creation
#

file(GLOB_RECURSE CPPCOMMON_HEADER_FILES "${CPPCOMMON_INCLUDE_DIR}/*.h")
file(GLOB_RECURSE CPPCOMMON_INLINE_FILES "${CPPCOMMON_INCLUDE_DIR}/*.inl")
file(GLOB_RECURSE CPPCOMMON_SOURCE_FILES "${CPPCOMMON_SOURCE_DIR}/*.cpp")

add_library(cppcommon
    ${CPPCOMMON_HEADER_FILES}
    ${CPPCOMMON_INLINE_FILES}
    ${CPPCOMMON_SOURCE_FILES}
)

add_library(CppCommon::CppCommon ALIAS cppcommon)
set_target_properties(cppcommon
    PROPERTIES
        EXPORT_NAME CppCommon
        FOLDER      "libraries"
)

target_include_directories(cppcommon
    PUBLIC
        "$<BUILD_INTERFACE:${CPPCOMMON_INCLUDE_DIR}>"
        "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>"
)

target_link_libraries(cppcommon
    PUBLIC
        Threads::Threads
        fmt::fmt
    PRIVATE
        "$<BUILD_INTERFACE:cppcommon-global-settings>"
        "$<BUILD_INTERFACE:cppcommon-platform-local-settings>"
        "$<BUILD_INTERFACE:cppcommon-coverage-local-settings>"
        cppcommon-export-settings
)

cppcommon_platform_create_targets()
cppcommon_tests_create_targets()
cppcommon_examples_create_targets()
cppcommon_performance_create_targets()
cppcommon_coverage_create_targets()

if(CPPCOMMON_ENABLE_TESTING)
    enable_testing()
endif()

#
# Install rule configuration
#

if(CPPCOMMON_ENABLE_INSTALL)
    install(
        TARGETS cppcommon
        EXPORT  ${CPPCOMMON_PACKAGE_EXPORT_SET}
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}" COMPONENT "${CPPCOMMON_INSTALL_COMPONENT}"
        LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}" COMPONENT "${CPPCOMMON_INSTALL_COMPONENT}"
        ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}" COMPONENT "${CPPCOMMON_INSTALL_COMPONENT}"
    )

    install(
        DIRECTORY   "${CPPCOMMON_INCLUDE_DIR}/"
        DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}"
        COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
        FILES_MATCHING
            PATTERN "*.h"
            PATTERN "*.inl"
    )

    get_target_property(CPPCOMMON_LIBRARY_TYPE cppcommon TYPE)
    set(CPPCOMMON_EXPORT_PRIVATE_SETTINGS OFF)
    if(CPPCOMMON_LIBRARY_TYPE STREQUAL "STATIC_LIBRARY")
        set(CPPCOMMON_EXPORT_PRIVATE_SETTINGS ON)

        install(
            TARGETS
                cppcommon-export-settings
                cppcommon-platform-export-settings
                cppcommon-tests-export-settings
                cppcommon-examples-export-settings
                cppcommon-performance-export-settings
                cppcommon-coverage-export-settings
            EXPORT    ${CPPCOMMON_PACKAGE_EXPORT_SET}
            COMPONENT "${CPPCOMMON_INSTALL_COMPONENT}"
        )
    endif()

    set(CPPCOMMON_PACKAGE_EXPORT_SUPPORTED ON)
    cppcommon_platform_install()

    configure_package_config_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/cmake/CppCommonConfig.cmake.in"
        "${CMAKE_CURRENT_BINARY_DIR}/${CPPCOMMON_PACKAGE_CONFIG_FILE}"
        INSTALL_DESTINATION "${CPPCOMMON_PACKAGE_DIR}"
    )

    install(
        EXPORT      ${CPPCOMMON_PACKAGE_EXPORT_SET}
        FILE        "${CPPCOMMON_PACKAGE_TARGETS_FILE}"
        NAMESPACE   CppCommon::
        DESTINATION "${CPPCOMMON_PACKAGE_DIR}"
        COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
    )

    install(
        FILES       "${CMAKE_CURRENT_BINARY_DIR}/${CPPCOMMON_PACKAGE_CONFIG_FILE}"
        DESTINATION "${CPPCOMMON_PACKAGE_DIR}"
        COMPONENT   "${CPPCOMMON_INSTALL_COMPONENT}"
    )

    cppcommon_tests_install()
    cppcommon_examples_install()
    cppcommon_performance_install()
    cppcommon_coverage_install()
endif()

#
# Documentation
#

if(CPPCOMMON_ENABLE_DOCS)
    if(NOT TARGET Doxygen::doxygen)
        find_package(Doxygen REQUIRED)
    endif()

    add_custom_target(cppcommon-docs
        COMMAND Doxygen::doxygen Doxyfile
        WORKING_DIRECTORY "${CPPCOMMON_DOCS_DIR}"
        VERBATIM
    )
endif()