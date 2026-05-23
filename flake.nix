{
  description = "C++ cmake template";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let pkgs = nixpkgs.legacyPackages.${system}; in {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.cmake pkgs.ninja pkgs.ccache
            pkgs.clang_19 pkgs.gcc14
            pkgs.llvmPackages_19.clang-tools
            pkgs.include-what-you-use
            pkgs.cppcheck
            pkgs.doxygen pkgs.graphviz
            pkgs.catch2_3 pkgs.fmt pkgs.spdlog pkgs.cli11 pkgs.gbenchmark
          ];
        };
      });
}
