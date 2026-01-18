{
  description = "Nebula tooling (macOS + x86_64 Linux)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;
    in {
      # 1️⃣ 直接暴露 nebula package
      packages = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          nebula = pkgs.nebula;
          default = pkgs.nebula;
        });

      # 2️⃣ devShell 仍然可选
      devShells = forAllSystems (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          default = pkgs.mkShell {
            packages = [ pkgs.nebula ];
          };
        });
    };
}
