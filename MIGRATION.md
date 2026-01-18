# 迁移指南

## 📋 将此配置迁移到其他设备

### 前置要求

1. 目标设备已安装 Nix 包管理器
2. Git 已安装

---

## 🐧 迁移到 Linux

### 步骤 1：安装 Nix

```bash
# 使用官方安装脚本（多用户模式，推荐）
curl -L https://nixos.org/nix/install | sh -s -- --daemon

# 重新加载 shell
source /etc/profile.d/nix.sh
```

### 步骤 2：启用 Flakes

```bash
mkdir -p ~/.config/nix
cat > ~/.config/nix/nix.conf <<EOF
experimental-features = nix-command flakes
EOF
```

### 步骤 3：克隆配置

```bash
# 首次克隆
git clone https://github.com/你的用户名/nix-config.git ~/nix-config
cd ~/nix-config

# 或者如果已有仓库
cd ~/nix-config
git pull
```

### 步骤 4：使用预定义的 Linux 配置

```bash
# 使用预定义的 Linux 配置
nix run home-manager/master -- switch --flake '.#wangyiran@linux'
```

### 步骤 5：自定义（如需要）

如果用户名或系统架构不同，编辑 `flake.nix` 添加新配置：

```nix
homeConfigurations = {
  # 现有配置...
  
  # 新增你的配置
  "你的用户名@服务器" = mkHome {
    system = "x86_64-linux";  # 或 "aarch64-linux"
    username = "你的用户名";
    homeDirectory = "/home/你的用户名";
  };
};
```

然后应用：

```bash
home-manager switch --flake '.#你的用户名@服务器'
```

---

## 🍎 迁移到另一台 macOS

### Intel Mac

编辑 `flake.nix` 添加 Intel Mac 配置：

```nix
"wangyiran@intel-mac" = mkHome {
  system = "x86_64-darwin";  # Intel Mac
  username = "wangyiran";
  homeDirectory = "/Users/wangyiran";
};
```

### Apple Silicon Mac

直接使用现有配置：

```bash
nix run home-manager/master -- switch --flake '.#wangyiran'
```

---

## 🔧 系统架构速查

| 设备类型 | system 值 |
|---------|-----------|
| Apple Silicon (M1/M2/M3) | `aarch64-darwin` |
| Intel Mac | `x86_64-darwin` |
| Linux (Intel/AMD 64位) | `x86_64-linux` |
| Linux (ARM64，如树莓派4) | `aarch64-linux` |

---

## 🎯 快速命令

```bash
# 查看当前系统架构
nix eval --expr 'builtins.currentSystem'

# 查看所有可用配置
nix flake show

# 构建但不激活（测试配置）
nix build '.#homeConfigurations.wangyiran.activationPackage'

# 回滚到上一个版本
home-manager generations
home-manager switch --flake '.#wangyiran' --rollback
```

---

## 📝 常见问题

### Q: 如何在新设备上保留本地差异？

**方案 1：使用 imports**

创建 `local.nix` 用于本地配置：

```nix
# local.nix (不提交到 git)
{ pkgs, ... }: {
  home.packages = with pkgs; [
    # 本机特有的工具
  ];
}
```

在 `home.nix` 中导入：

```nix
imports = [
  ./local.nix  # 将 local.nix 添加到 .gitignore
];
```

**方案 2：使用环境变量或主机名判断**

```nix
{ pkgs, lib, ... }:
let
  isLinux = pkgs.stdenv.isLinux;
  isDarwin = pkgs.stdenv.isDarwin;
in {
  home.packages = with pkgs; [
    # 通用工具
    kubectl k9s
  ] ++ lib.optionals isLinux [
    # Linux 特有工具
    htop
  ] ++ lib.optionals isDarwin [
    # macOS 特有工具
  ];
}
```

### Q: 配置出错了怎么办？

```bash
# 查看当前和历史版本
home-manager generations

# 回滚到上一个版本
home-manager switch --flake '.#wangyiran' --rollback

# 回滚到特定版本
/nix/store/xxx-home-manager-generation/activate
```
