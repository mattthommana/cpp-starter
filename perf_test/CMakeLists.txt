find_package(benchmark REQUIRED)

add_executable(perf_tests perf_tests.cpp)

target_link_libraries(
  perf_tests
  PRIVATE myproject::myproject_options
          myproject::myproject_warnings
          myproject::sample_library
          benchmark::benchmark)

myproject_configure_linker(perf_tests)
