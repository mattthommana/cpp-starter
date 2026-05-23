# cpp-starter

Minimal C++ monorepo template using **CMake**, **Nix**, and **direnv**.

## What's included

| Feature | Details |
|---------|---------|
| Build system | CMake 3.29+, Ninja |
| Dev environment | Nix flake + direnv (`use flake`) |
| CI | CircleCI (gcc, clang, ASan/UBSan, TSan jobs) |
| Sanitizers | ASan, UBSan, TSan, MSan, LSan (platform-dependent defaults) |
| Static analysis | clang-tidy, cppcheck, include-what-you-use |
| Security hardening | `_FORTIFY_SOURCE=3`, stack protector, CF protection |
| Testing | Catch2 v3 (unit, constexpr, relaxed-constexpr) |
| Coverage | gcovr (HTML + Cobertura) |
| Docs | Doxygen (opt-in via `-Dmyproject_ENABLE_DOXYGEN=ON`) |
| Linker choice | `myproject_USER_LINKER_OPTION` (DEFAULT/LLD/GOLD/MOLD/…) |
| Editor | clangd via `compile_commands.json` · ctags (`ctags -R src/`) |

## Repository layout

```
src/
  sample_library/         ← example shared/static library
    include/myproject/    ← public headers (installed to include/)
    sample_library.cpp
    CMakeLists.txt
  intro/                  ← example executable (CLI11 + fmt + spdlog)
    main.cpp
    CMakeLists.txt
test/                     ← Catch2 unit + constexpr tests
configured_files/         ← CMake-generated config.hpp (version, git SHA)
cmake/                    ← reusable CMake modules
.circleci/config.yml      ← CI jobs
flake.nix                 ← Nix dev shell + package output
.envrc                    ← direnv hook (`use flake`)
.clangd                   ← clangd config pointing at compile_commands.json
```

## Getting started

### 1. Enter the dev environment

Requires [Nix](https://nixos.org/download/) with flakes enabled and
[nix-direnv](https://github.com/nix-community/nix-direnv).

```sh
direnv allow          # first time only — builds the Nix closure
```

Or without direnv:

```sh
nix develop
```

### 2. Configure and build

```sh
# Debug build with Clang (ASan + UBSan enabled by default)
cmake --preset unixlike-clang-debug
cmake --build out/build/unixlike-clang-debug

# Release build with GCC
cmake --preset unixlike-gcc-release
cmake --build out/build/unixlike-gcc-release
```

Available presets: `unixlike-{gcc,clang}-{debug,release}`,
`unixlike-clang-asan`, `unixlike-clang-tsan`.

### 3. Run tests

```sh
ctest --preset test-unixlike-clang-debug
```

### 4. Build the Nix package

```sh
nix build             # installs to ./result/bin/intro
```

### 5. Sanitizer presets

| Preset | Sanitizers |
|--------|-----------|
| `unixlike-clang-asan` | AddressSanitizer + UndefinedBehaviorSanitizer |
| `unixlike-clang-tsan` | ThreadSanitizer |

```sh
cmake --preset unixlike-clang-asan
cmake --build out/build/unixlike-clang-asan
ctest --preset test-unixlike-clang-asan
```

## CMake options

All options follow the `myproject_` prefix.

| Option | Default (top-level) | Description |
|--------|--------------------|-|
| `myproject_ENABLE_HARDENING` | ON | Stack protector, `_FORTIFY_SOURCE=3`, CF protection |
| `myproject_ENABLE_SANITIZER_ADDRESS` | ON (if supported) | AddressSanitizer |
| `myproject_ENABLE_SANITIZER_UNDEFINED` | ON (if supported) | UndefinedBehaviorSanitizer |
| `myproject_ENABLE_SANITIZER_THREAD` | OFF | ThreadSanitizer |
| `myproject_ENABLE_SANITIZER_MEMORY` | OFF | MemorySanitizer |
| `myproject_ENABLE_CLANG_TIDY` | ON | clang-tidy |
| `myproject_ENABLE_CPPCHECK` | ON | cppcheck |
| `myproject_ENABLE_INCLUDE_WHAT_YOU_USE` | ON | include-what-you-use |
| `myproject_ENABLE_COVERAGE` | OFF | gcov/llvm-cov instrumentation |
| `myproject_ENABLE_IPO` | ON | Link-time optimisation |
| `myproject_ENABLE_CACHE` | ON | ccache |
| `myproject_ENABLE_DOXYGEN` | OFF | Doxygen docs |
| `myproject_WARNINGS_AS_ERRORS` | ON | `-Werror` / `/WX` |
| `BUILD_TESTING` | ON | Catch2 test targets |

## Adding a new component

1. Create `src/<name>/` with a `CMakeLists.txt`.
2. Add `add_subdirectory(<name>)` in `src/CMakeLists.txt`.
3. Link `myproject_options` and `myproject_warnings` to inherit build settings.
4. Add headers under `src/<name>/include/<name>/` for a clean install path.

## Editor integration

### clangd / LSP (Neovim, Vim with CoC/vim-lsp, VS Code)

`compile_commands.json` is written to the build directory automatically.
The `.clangd` file at the repo root points clangd at the default debug preset.
To use a different preset update `CompilationDatabase` in `.clangd`, or symlink:

```sh
ln -sf out/build/unixlike-clang-debug/compile_commands.json compile_commands.json
```

### ctags

```sh
ctags -R src/
```

This generates a `tags` file in the repo root for `:tag` / `<C-]>` navigation.

## Testing

See the [Catch2 tutorial](https://github.com/catchorg/Catch2/blob/master/docs/tutorial.md).

Constexpr tests in `test/constexpr_tests.cpp` exercise `factorial_constexpr` at
compile time via `STATIC_REQUIRE`; `relaxed_constexpr_tests` re-runs them at
runtime for easier debugging.

## Coverage

```sh
cmake --preset unixlike-gcc-debug -Dmyproject_ENABLE_COVERAGE=ON
cmake --build out/build/unixlike-gcc-debug
ctest --preset test-unixlike-gcc-debug
gcovr --config gcovr.cfg
# report written to out/coverage/index.html
```
