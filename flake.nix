{
  description = "Minimal C++ monorepo template — CMake + Nix + CircleCI";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # Libraries consumed by the project targets
        projectDeps = [ pkgs.fmt pkgs.spdlog pkgs.cli11 ];

      in {
        # ── Nix package ──────────────────────────────────────────────────────
        # `nix build` produces the installed project under result/.
        # Analysis tools (clang-tidy, cppcheck, iwyu) are disabled here;
        # they run in the dev shell where the full toolchain is available.
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "myproject";
          version = "0.0.2";
          src = ./.;

          nativeBuildInputs = [ pkgs.cmake pkgs.ninja ];
          buildInputs = projectDeps;

          cmakeFlags = [
            "-DCMAKE_BUILD_TYPE=Release"
            "-Dmyproject_ENABLE_CLANG_TIDY=OFF"
            "-Dmyproject_ENABLE_CPPCHECK=OFF"
            "-Dmyproject_ENABLE_INCLUDE_WHAT_YOU_USE=OFF"
            "-DBUILD_TESTING=OFF"
          ];
        };

        # ── Dev shell ────────────────────────────────────────────────────────
        # `nix develop` (or direnv with `use flake`) drops you into an
        # environment with the full toolchain: compilers, analysis tools,
        # test framework, coverage tools.
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.cmake pkgs.ninja pkgs.ccache
            pkgs.clang_19 pkgs.gcc14
            pkgs.llvmPackages_19.clang-tools   # clang-tidy
            pkgs.include-what-you-use
            pkgs.cppcheck
            pkgs.doxygen pkgs.graphviz
            pkgs.gcovr
            # Vim/editor integration
            pkgs.universal-ctags   # ctags for tag jumping; clangd (above) handles LSP
          ] ++ projectDeps ++ [ pkgs.catch2_3 ];
        };
      });
}
