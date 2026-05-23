add_executable(intro main.cpp)

target_link_libraries(
  intro
  PRIVATE myproject::myproject_options
          myproject::myproject_warnings
          CLI11::CLI11
          fmt::fmt
          spdlog::spdlog
          myproject::sample_library)

myproject_configure_linker(intro)

target_include_directories(intro PRIVATE "${CMAKE_BINARY_DIR}/configured_files/include")

install(TARGETS intro RUNTIME DESTINATION bin)
