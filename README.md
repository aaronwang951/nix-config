# Nix Configuration

这是 wangyiran 的 Nix 和 Home Manager 配置。

## 📚 文档

- 📖 **[WORKFLOW.md](./WORKFLOW.md)** - 日常工作流：如何安装、试用、管理工具
- 🚀 **[MIGRATION.md](./MIGRATION.md)** - 迁移指南：如何将配置应用到其他设备

## 结构

```
nix-config/
├── flake.nix              # 主 flake 配置
└── home.nix               # Home Manager 配置和包列表
```

## 包含的工具

- **nebula**: VPN 网络工具
- **age**: 现代加密工具
- **k9s**: Kubernetes 集群管理 TUI
- **kubectl**: Kubernetes 命令行工具
- **sops**: secrets 加密管理工具

## 使用方法

### 初次安装

```bash
# macOS (Apple Silicon)
nix run home-manager/master -- switch --flake '.#wangyiran'

# Linux
nix run home-manager/master -- switch --flake '.#wangyiran@linux'
```

### 更新配置

修改 `home.nix` 后，应用更改：

```bash
home-manager switch --flake '.#wangyiran'
```

### 临时试用工具

在决定安装前，可以临时试用：

```bash
# 直接运行（用完即走）
nix run nixpkgs#工具名

# 进入临时 shell（可以使用多个工具）
nix shell nixpkgs#工具1 nixpkgs#工具2
```

详见 [WORKFLOW.md](./WORKFLOW.md)

### 更新包版本

```bash
# 更新所有输入
nix flake update

# 只更新特定输入
nix flake lock --update-input nixpkgs
```

### 查看已安装的包

```bash
home-manager packages
```

## 自定义配置

### 添加更多工具

编辑 `home.nix`，在 `home.packages` 列表中添加新的包：

```nix
home.packages = with pkgs; [
  nebula
  age
  k9s
  kubectl
  sops
  # 添加新工具
  htop
  jq
  ripgrep
];
```

### 配置其他程序

在 `home.nix` 中添加程序配置，例如：

```nix
programs.git = {
  enable = true;
  userName = "Your Name";
  userEmail = "your@email.com";
};

programs.zsh = {
  enable = true;
  enableCompletion = true;
  shellAliases = {
    ll = "ls -la";
  };
};
```

## 注意事项

- 系统架构：aarch64-darwin (Apple Silicon Mac)
- Home Manager 会将工具安装到你的 PATH 中
- 配置更改后需要运行 `home-manager switch` 才能生效
