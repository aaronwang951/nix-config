{ config, pkgs, ... }:

{
  # Home Manager 基本配置
  home.username = "wangyiran";
  home.homeDirectory = "/Users/wangyiran";
  
  # 版本兼容性
  home.stateVersion = "24.05";

  # 让 Home Manager 管理自己
  programs.home-manager.enable = true;

  # 可以在这里添加其他配置
  # 例如：
  # programs.git = {
  #   enable = true;
  #   userName = "Your Name";
  #   userEmail = "your@email.com";
  # };
}
