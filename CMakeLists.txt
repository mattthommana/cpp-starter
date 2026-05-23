cmake_minimum_required(VERSION 3.29)

# Disable modules support — broken with clang-tidy at the moment
cmake_policy(SET CMP0155 OLD)

# Only set the cxx_standard if it is not set by someone else
if(NOT DEFINED CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 23)
endif()

# Needed when mixing PCH with different -std= flags
set(CMAKE_CXX_EXTENSIONS OFF)

project(
  myproject
  VERSION 0.0.2
  DESCRIPTION "Minimal C++ monorepo template"
  LANGUAGES CXX C)

include(cmake/PreventInSourceBuilds.cmake)
include(ProjectOptions.cmake)

myproject_setup_options()

myproject_global_options()
include(Dependencies.cmake)
myproject_setup_dependencies()

myproject_local_options()

set(CMAKE_CXX_VISIBILITY_PRESET hidden)

# Embed the git SHA in the build (optional; passed by CI via -DGIT_SHA=...)
set(GIT_SHA "Unknown" CACHE STRING "SHA this build was generated from")
string(SUBSTRING "${GIT_SHA}" 0 8 GIT_SHORT_SHA)

target_compile_features(myproject_options INTERFACE cxx_std_${CMAKE_CXX_STANDARD})

add_library(myproject::myproject_options ALIAS myproject_options)
add_library(myproject::myproject_warnings ALIAS myproject_warnings)

add_subdirectory(configured_files)
add_subdirectory(src)

# Tests are only built when this is the top-level project
if(NOT PROJECT_IS_TOP_LEVEL)
  return()
endif()

include(CTest)
if(BUILD_TESTING)
  add_subdirectory(test)
endif()

option(myproject_ENABLE_DOXYGEN "Enable doxygen docs" OFF)
if(myproject_ENABLE_DOXYGEN)
  include(cmake/Doxygen.cmake)
  myproject_enable_doxygen("")
endif()
