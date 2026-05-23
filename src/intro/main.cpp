#include <CLI/CLI.hpp>
#include <fmt/format.h>
#include <spdlog/spdlog.h>

#include <myproject/sample_library.hpp>
#include <internal_use_only/config.hpp>

#include <cstdlib>
#include <optional>
#include <string>

int main(int argc, const char **argv)
{
  CLI::App app{ fmt::format("{} version {}", myproject::cmake::project_name, myproject::cmake::project_version) };

  std::optional<std::string> message;
  app.add_option("-m,--message", message, "A message to print back out");

  bool show_version = false;
  app.add_flag("--version", show_version, "Show version information");

  CLI11_PARSE(app, argc, argv);

  if (show_version) {
    fmt::print("{}\n", myproject::cmake::project_version);
    return EXIT_SUCCESS;
  }

  if (message) {
    spdlog::info("Message: {}", *message);
    fmt::print("{}\n", *message);
  }

  fmt::print("factorial(10) = {}\n", factorial(10));

  return EXIT_SUCCESS;
}
