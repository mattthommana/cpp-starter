# find_package(Catch2) was already called in Dependencies.cmake;
# catch_discover_tests is provided by Catch2's config package automatically.

# Smoke-test: the CLI must respond to --help and --version
add_test(NAME cli.has_help COMMAND intro --help)
add_test(NAME cli.version_matches COMMAND intro --version)
set_tests_properties(cli.version_matches PROPERTIES
  PASS_REGULAR_EXPRESSION "${PROJECT_VERSION}")

# CMake-script regression tests for Sanitizers.cmake (issue #141)
add_test(
  NAME cmake.sanitizers.apple_excludes_leak
  COMMAND ${CMAKE_COMMAND} -P
          ${CMAKE_CURRENT_SOURCE_DIR}/cmake/test_sanitizers_apple_excludes_leak.cmake)
add_test(
  NAME cmake.sanitizers.non_apple_includes_leak
  COMMAND ${CMAKE_COMMAND} -P
          ${CMAKE_CURRENT_SOURCE_DIR}/cmake/test_sanitizers_non_apple_includes_leak.cmake)

# Unit tests
add_executable(tests tests.cpp)
target_link_libraries(tests PRIVATE
  myproject::myproject_warnings
  myproject::myproject_options
  myproject::sample_library
  Catch2::Catch2WithMain)
myproject_configure_linker(tests)

catch_discover_tests(tests
  TEST_PREFIX "unittests."
  REPORTER XML
  OUTPUT_DIR .
  OUTPUT_PREFIX "unittests."
  OUTPUT_SUFFIX .xml)

# Constexpr tests (compile-time assertions)
add_executable(constexpr_tests constexpr_tests.cpp)
target_link_libraries(constexpr_tests PRIVATE
  myproject::myproject_warnings
  myproject::myproject_options
  myproject::sample_library
  Catch2::Catch2WithMain)
myproject_configure_linker(constexpr_tests)

catch_discover_tests(constexpr_tests
  TEST_PREFIX "constexpr."
  REPORTER XML
  OUTPUT_DIR .
  OUTPUT_PREFIX "constexpr."
  OUTPUT_SUFFIX .xml)

# Same tests without static-require so failures can be debugged at runtime
add_executable(relaxed_constexpr_tests constexpr_tests.cpp)
target_link_libraries(relaxed_constexpr_tests PRIVATE
  myproject::myproject_warnings
  myproject::myproject_options
  myproject::sample_library
  Catch2::Catch2WithMain)
target_compile_definitions(relaxed_constexpr_tests PRIVATE -DCATCH_CONFIG_RUNTIME_STATIC_REQUIRE)
myproject_configure_linker(relaxed_constexpr_tests)

catch_discover_tests(relaxed_constexpr_tests
  TEST_PREFIX "relaxed_constexpr."
  REPORTER XML
  OUTPUT_DIR .
  OUTPUT_PREFIX "relaxed_constexpr."
  OUTPUT_SUFFIX .xml)
