{
  description = "wangyiran's Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      # 定义多个配置
      mkHome = { system, username, homeDirectory }: 
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit system; };
          modules = [ 
            ./home.nix
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
            }
          ];
        };
    in {
      homeConfigurations = {
        # macOS 配置
        "wangyiran" = mkHome {
          system = "aarch64-darwin";
          username = "wangyiran";
          homeDirectory = "/Users/wangyiran";
        };

        # Linux 配置示例（可选）
        "wangyiran@linux" = mkHome {
          system = "x86_64-linux";
          username = "wangyiran";
          homeDirectory = "/home/wangyiran";
        };
      };
    };
}
