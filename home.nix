{ pkgs, ... }:

{
  # username 和 homeDirectory 由 flake.nix 注入
  home.stateVersion = "24.05";

  # 安装的包
  home.packages = with pkgs; [
    # DevOps 工具
    nebula
    kubectl
    k9s
    
    # 加密和 secrets 管理
    age
    sops

    # db
    postgresql
  ];

  # 让 Home Manager 管理自己
  programs.home-manager.enable = true;
}
