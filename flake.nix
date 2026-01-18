{
  description = "wangyiran's Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cli-tools.url = "path:./home-manager";
  };

  outputs = { self, nixpkgs, home-manager, cli-tools }:
    let
      system = "aarch64-darwin";
      pkgs = import nixpkgs { inherit system; };
    in {
      homeConfigurations."wangyiran" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        
        modules = [
          ./home.nix
          {
            home.packages = [
              cli-tools.packages.${system}.default
            ];
          }
        ];
      };
    };
}
