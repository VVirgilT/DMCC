# Bundle the existing toolchain and SDL runtime alongside the Windows player.
set(CMAKE_GET_RUNTIME_DEPENDENCIES_PLATFORM "windows+pe")
set(CMAKE_GET_RUNTIME_DEPENDENCIES_TOOL "objdump")
set(CMAKE_GET_RUNTIME_DEPENDENCIES_COMMAND "${CMAKE_OBJDUMP}")
file(GET_RUNTIME_DEPENDENCIES
    EXECUTABLES "${PLAYER}"
    DIRECTORIES "${COMPILER_BIN}" "${SDL_BIN}"
    PRE_EXCLUDE_REGEXES "^api-ms-" "^ext-ms-"
    POST_EXCLUDE_REGEXES ".*[/\\][Ss][Yy][Ss][Tt][Ee][Mm]32[/\\].*" ".*[/\\][Ss][Yy][Ss][Ww][Oo][Ww]64[/\\].*"
    RESOLVED_DEPENDENCIES_VAR dependencies
    UNRESOLVED_DEPENDENCIES_VAR missing)
if(missing)
    message(FATAL_ERROR "Cannot bundle native runtime dependencies: ${missing}")
endif()
get_filename_component(destination "${PLAYER}" DIRECTORY)
foreach(dependency IN LISTS dependencies)
    execute_process(COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${dependency}" "${destination}"
        COMMAND_ERROR_IS_FATAL ANY)
endforeach()
