cmake_minimum_required(VERSION 3.25)
project(
    flight 
    VERSION 0.4.0
    LANGUAGES CXX
    )

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# never throw. never ask for type information at runtime.
add_compile_options(-fno-exceptions -fno-rtti)

# every warning is on. every warning is an error.
set(FLIGHT_WARNINGS
    -Wall
    -Wextra
    -Wpedantic
    -Wshadow
    -Wconversion
    -Wsign-conversion
    -Werror)

# =========
# sanitizer
# =========
option(FLIGHT_SANITIZE "Build with AddressSanitizer and UndefinedBehaviorSanitizer" OFF)
if(FLIGHT_SANITIZE)
    add_compile_options(
        -fsanitize=address,undefined
        -fno-sanitize-recover=all
        -fno-omit-frame-pointer)
    add_link_options(-fsanitize=address,undefined)
endif()

# ===============
# get googletest
# ===============
include(FetchContent)
FetchContent_Declare(
    googletest
    URL https://github.com/google/googletest/releases/download/v1.18.0/googletest-1.18.0.tar.gz
    URL_HASH SHA256=6e3191c1455468b3fc35a417fb565c1c5071aee1b7e7f85e30cf48a98d37d8b5
    SYSTEM)
set(INSTALL_GTEST OFF)
if(CMAKE_CROSSCOMPILING)
    set(gtest_disable_pthreads ON)
endif()
FetchContent_MakeAvailable(googletest)

# the arm target has no file system and newlib has no posix regex
if(CMAKE_CROSSCOMPILING)
    target_compile_definitions(gtest PUBLIC
        GTEST_HAS_FILE_SYSTEM=0
        GTEST_HAS_POSIX_RE=0
        _POSIX_C_SOURCE=200809L)
endif()

# =====
# src
# =====
add_library(flight_core
    src/version.cpp)
target_include_directories(flight_core PUBLIC src)
target_compile_options(flight_core PRIVATE ${FLIGHT_WARNINGS})
# the project version, for the version module and its test
set(FLIGHT_VERSION_DEFINITIONS
    FLIGHT_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
    FLIGHT_VERSION_MINOR=${PROJECT_VERSION_MINOR}
    FLIGHT_VERSION_PATCH=${PROJECT_VERSION_PATCH}
    )
target_compile_definitions(flight_core PRIVATE ${FLIGHT_VERSION_DEFINITIONS})

# ========
# testing
# ========
enable_testing()
add_executable(flight_tests
    tests/smoke_test.cpp
    tests/version_test.cpp
    )
target_link_libraries(flight_tests PRIVATE 
    flight_core 
    GTest::gtest_main
    )
target_compile_options(flight_tests PRIVATE ${FLIGHT_WARNINGS})
target_compile_definitions(flight_tests PRIVATE ${FLIGHT_VERSION_DEFINITIONS})

# ===============
# static analysis
# ===============
option(FLIGHT_STATIC_ANALYSIS "Run clang-tidy and cppcheck on the project's targets" OFF)
if(FLIGHT_STATIC_ANALYSIS)
    find_program(CLANG_TIDY_EXE NAMES clang-tidy REQUIRED)
    find_program(CPPCHECK_EXE NAMES cppcheck REQUIRED)
    set(FLIGHT_CPPCHECK
        ${CPPCHECK_EXE}
        --enable=warning,performance,portability
        --error-exitcode=1
        --inline-suppr
    )
    set_target_properties(flight_core flight_tests PROPERTIES
        CXX_CLANG_TIDY ${CLANG_TIDY_EXE}
        CXX_CPPCHECK "${FLIGHT_CPPCHECK}"
    )
endif()

# test coverage - mc/dc
option(FLIGHT_COVERAGE "Build with gcov line, branch and condition coverage" OFF)
if(FLIGHT_COVERAGE)
    target_compile_options(flight_core PRIVATE --coverage -fcondition-coverage)
    target_link_options(flight_tests PRIVATE --coverage)
endif()

if(CMAKE_CROSSCOMPILING)
    target_sources(flight_tests PRIVATE arm/startup.cpp)
    add_test(NAME flight_tests COMMAND flight_tests)
else()
    include(GoogleTest)
    gtest_discover_tests(flight_tests)
endif()
