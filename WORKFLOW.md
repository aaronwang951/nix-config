# 日常工作流

## 🔍 安装新工具的完整流程

### 流程图

```
发现新工具
    ↓
临时试用（nix shell/run）
    ↓
喜欢？
    ├─ 否 → 退出 shell，自动清理 ✓
    └─ 是 → 继续
        ↓
    查找包名（nix search）
        ↓
    添加到 home.nix
        ↓
    应用配置（home-manager switch）
        ↓
    提交到 git
```

---

## 📦 实战示例

### 场景 1：临时使用 ripgrep 搜索项目

```bash
# 进入临时 shell
nix shell nixpkgs#ripgrep

# 使用工具
rg "TODO" --type rust

# 退出 shell
exit  # ripgrep 自动从 PATH 中消失
```

### 场景 2：评估 btop（更好的 top）

```bash
# 直接运行（无需安装）
nix run nixpkgs#btop

# 觉得好用！决定安装
```

**步骤：**

1. **查找准确的包名**
```bash
nix search nixpkgs btop
# 输出：
# * legacyPackages.aarch64-darwin.btop (1.2.13)
#   Resource monitor
```

2. **编辑配置**
```bash
vim ~/nix-config/home.nix
```

添加到 `home.packages`：
```nix
home.packages = with pkgs; [
  # ... 现有工具
  
  # 系统监控
  btop
];
```

3. **应用配置**
```bash
cd ~/nix-config
home-manager switch --flake '.#wangyiran'
```

4. **验证**
```bash
which btop
btop --version
```

5. **提交到 git**
```bash
git add home.nix
git commit -m "Add btop for system monitoring"
git push
```

---

## 🎨 场景 3：试用多个工具后选择最喜欢的

假设你想找一个好的文件搜索工具：

```bash
# 一次性加载多个工具进行对比
nix shell nixpkgs#fd nixpkgs#ripgrep nixpkgs#fzf

# 对比使用
fd "*.nix"              # fd 的方式
rg --files | grep nix   # ripgrep 的方式  
fzf                     # fzf 交互式选择

# 决定后，只把喜欢的加入配置
# 比如选择了 fd 和 fzf
```

---

## 🔄 更新工具版本

### 更新所有包到最新版本

```bash
cd ~/nix-config

# 1. 更新 flake inputs
nix flake update

# 2. 查看会更新什么
git diff flake.lock

# 3. 应用更新
home-manager switch --flake '.#wangyiran'

# 4. 提交更新
git add flake.lock
git commit -m "Update packages"
git push
```

### 只更新特定 input

```bash
# 只更新 nixpkgs
nix flake lock --update-input nixpkgs

# 只更新 home-manager
nix flake lock --update-input home-manager
```

---

## 🗑️ 删除不需要的工具

```bash
# 1. 从 home.nix 中移除包名
vim ~/nix-config/home.nix

# 2. 应用配置
home-manager switch --flake '.#wangyiran'

# 3. 可选：清理未使用的包
nix-collect-garbage -d
```

---

## 🔍 查找包的技巧

### 方法 1：在线搜索（最方便）

访问：https://search.nixos.org/packages

### 方法 2：命令行搜索

```bash
# 精确搜索
nix search nixpkgs ripgrep

# 模糊搜索
nix search nixpkgs 'docker.*compose'

# 查看包的详细信息
nix eval nixpkgs#ripgrep.meta.description
```

### 方法 3：查看包的所有可用版本

```bash
# 查看不同分支的版本
nix search github:NixOS/nixpkgs/nixos-unstable#ripgrep
nix search github:NixOS/nixpkgs/nixos-23.11#ripgrep
```

---

## 🎯 常用工具分类

### 开发工具
```nix
home.packages = with pkgs; [
  # 语言工具链
  nodejs python3 go rustup
  
  # 编辑器
  neovim vscode
  
  # 版本控制
  git gh lazygit
];
```

### 系统工具
```nix
home.packages = with pkgs; [
  # 监控
  htop btop
  
  # 网络
  curl wget httpie
  
  # 文件操作
  ripgrep fd fzf
];
```

### DevOps 工具
```nix
home.packages = with pkgs; [
  # 容器
  docker kubectl k9s
  
  # 基础设施
  terraform ansible
  
  # 云
  awscli2 azure-cli
];
```

---

## 💡 高级技巧

### 使用特定版本的包

```bash
# 临时使用特定 commit 的包
nix shell github:NixOS/nixpkgs/abc123#ripgrep

# 在配置中固定版本
# 修改 flake.nix inputs:
nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-23.11";
```

### 本地覆盖包版本

```nix
{ pkgs, ... }:
{
  home.packages = [
    (pkgs.ripgrep.override {
      # 自定义构建选项
    })
  ];
}
```

### 条件安装（根据操作系统）

```nix
{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    # 所有平台
    kubectl k9s
  ] ++ lib.optionals pkgs.stdenv.isLinux [
    # 仅 Linux
    systemd
  ] ++ lib.optionals pkgs.stdenv.isDarwin [
    # 仅 macOS
    darwin.trash
  ];
}
```

---

## 🆘 故障排查

### 配置错误了怎么办？

```bash
# 查看所有历史版本
home-manager generations

# 回滚到上一个版本
home-manager switch --rollback

# 激活特定版本
/nix/store/xxx-home-manager-generation/activate
```

### 包冲突怎么办？

```bash
# 检查当前安装的包
nix profile list

# 移除冲突的包
nix profile remove <index>

# 重新应用 Home Manager 配置
home-manager switch --flake '.#wangyiran'
```

### 配置语法错误？

```bash
# 检查 flake 配置
nix flake check

# 只构建不激活（测试配置）
nix build '.#homeConfigurations.wangyiran.activationPackage'
```

---

## 📊 查看系统状态

```bash
# 查看已安装的包
home-manager packages

# 查看配置历史
home-manager generations

# 查看占用空间
nix path-info -rsSh ~/.nix-profile

# 清理旧版本和垃圾
nix-collect-garbage -d
```
