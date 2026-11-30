# @brief    Configure Clang compiler settings
# @details  Populate platform settings targets with Clang compile definitions and compiler and linker options
function(cppcommon_platform_configure_compiler_settings)
    target_compile_options(cppcommon-platform-global-settings
        INTERFACE
            $<$<COMPILE_LANGUAGE:CXX>:-stdlib=libc++>
    )

    target_link_options(cppcommon-platform-global-settings
        INTERFACE
            $<$<LINK_LANGUAGE:CXX>:-stdlib=libc++>
    )

    if(MSVC)
        target_compile_options(cppcommon-platform-global-settings
            INTERFACE
                /bigobj
                /utf-8
                /Zc:__cplusplus
                /W4
                /WX
                /wd4100
                /wd4250
        )
    else()
        target_compile_options(cppcommon-platform-global-settings
            INTERFACE
                -Wall
                -Werror
                -Wshadow
                -pedantic
        )

        if(MINGW)
            target_compile_options(cppcommon-platform-global-settings
                INTERFACE
                    -Wa,-mbig-obj
            )

            target_link_options(cppcommon-platform-global-settings
                INTERFACE
                    -static-libgcc
                    -static-libstdc++
            )
        endif()
    endif()

    target_compile_definitions(cppcommon-platform-global-settings
        INTERFACE
            WIN32
            WIN32_LEAN_AND_MEAN
            _CRT_SECURE_NO_DEPRECATE
            _SILENCE_ALL_CXX17_DEPRECATION_WARNINGS
            _WIN32_WINNT=0x0A00
    )
endfunction()
