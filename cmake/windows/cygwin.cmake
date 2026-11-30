# @brief    Configure Cygwin compiler settings
# @details  Populate platform settings targets with Cygwin compile definitions and compiler and linker options
function(cppcommon_platform_configure_compiler_settings)
    if(CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
        target_compile_options(cppcommon-platform-global-settings
            INTERFACE
                $<$<COMPILE_LANGUAGE:CXX>:-stdlib=libc++>
        )

        target_link_options(cppcommon-platform-global-settings
            INTERFACE
                $<$<LINK_LANGUAGE:CXX>:-stdlib=libc++>
        )
    endif()

    target_compile_options(cppcommon-platform-global-settings
        INTERFACE
            -Wall
            -Werror
            -Wshadow
            -pedantic
    )

    if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
        target_compile_options(cppcommon-platform-global-settings
            INTERFACE
                -Wno-maybe-uninitialized
                -Wno-overflow
                -Wno-restrict
                -Wno-stringop-overflow
        )
    endif()

    target_compile_definitions(cppcommon-platform-global-settings
        INTERFACE
            WIN32
            WIN32_LEAN_AND_MEAN
            _WIN32_WINNT=0x0A00
    )
endfunction()
