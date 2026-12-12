# nixos-config

面向双主机的选项驱动 NixOS + Home Manager 配置仓库：已移除 `NixOS-WorkCloud`、`nix-maid`、`import-tree`、`presets.nix`、`impermanence`、`nix-cachyos-kernel` 与 KDE Plasma。

## 主机

| 主机 | 原名称 | 用途 |
| --- | --- | --- |
| `studio` | `NixOS-WorkTable` | 桌面主力机：`nixos-unstable` 默认内核 + 开源 NVIDIA 独显模块、`disko` + Btrfs 每次开机重置 `@root` + `preservation`、Niri（`niri-flake`）+ Ashell + greetd |
| `core` | `onyx` | WSL 开发环境（`nixos-wsl`、镜像代理、Nixvim、`llm-agents.nix`） |

## 目录结构

```text
nixos-config/
├── flake.nix                  # Flake 输入（nixos-unstable 最新滚动、llm-agents.nix）与轻量 flake-parts 入口
├── flake.lock
├── hosts/
│   ├── studio/                # default.nix（my.* 开关）、disko.nix、hardware.nix
│   └── core/                  # WSL 主机配置
├── modules/
│   ├── core/                  # default.nix（Nix/Lix/nh/Locale/Boot/Dev/Users/HM/llm-agents）、theme.nix（调色板 + my.theme）
│   ├── hardware/              # default.nix（AMD + NVIDIA）、btrfs-persist.nix（rollback-root + preservation）
│   ├── desktop/               # default.nix（PipeWire/字体/Fcitx5/Portals/greetd/Niri/应用/Steam）
│   ├── services/              # virt.nix
│   └── home/                  # common.nix（Zsh/Starship/Yazi/Git/btop/Fastfetch）、neovim.nix（Nixvim）、desktop/{niri,environment,vscode}.nix
├── overlays/                  # default.nix、rkdeveloptool-gui.nix
└── templates/                 # Rust、C++ 独立 devShell 模板
```

## 日常检查与切换

新增 `.nix` 文件后先执行 `git add -N .` 让 Git 原生 Flake 识别，不再使用 `path:.`：

```sh
git add -N .
nix flake check --no-build

nh os test
nh os boot
nh clean all --keep 5
```

## Live ISO 重装 `studio`（`disko` + Btrfs + `preservation`）

> ⚠️ `hosts/studio/disko.nix` 采用整盘 GPT 布局，`disko --mode destroy,format,mount` 会清空指定整盘。双系统请先确认目标盘 ID，避免误删 Windows 盘。

1. 查看并填写 `hosts/studio/disko.nix` 中的 `device`（不要使用分区路径）：

   ```sh
   ls -l /dev/disk/by-id/
   ```

2. 分区、创建 Btrfs 子卷（`@root`、`@nix`、`@persist`、`@log` 与只读空快照 `@root-blank`）并挂载到 `/mnt`：

   ```sh
   sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- \
     --mode destroy,format,mount ./hosts/studio/disko.nix
   findmnt -R /mnt
   ```

3. 写入持久化登录密码哈希（因开启 `users.mutableUsers = false`）：

   ```sh
   sudo install -d -m 0700 /mnt/persist/secrets
   mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
   sudo chmod 0600 /mnt/persist/secrets/password
   ```

4. 生成不含文件系统的 `hardware.nix` 并安装：

   ```sh
   sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/studio/hardware.nix
   sudo nixos-install --flake .#studio
   ```

## 安装与切换 `core`（Windows NixOS-WSL）

### 前置条件（Windows 端）

`hosts/core/default.nix` 默认通过 `http://127.0.0.1:7890` 使用宿主机代理，请在 Windows 的 `%USERPROFILE%\.wslconfig` 中保持镜像网络：

```ini
[wsl2]
networkingMode=mirrored
```

### 全新安装

1. 从 [NixOS-WSL Releases](https://github.com/nix-community/NixOS-WSL/releases) 下载 `nixos.wsl`，在 PowerShell 中导入并启动（安装目录可按需修改）：

   ```powershell
   wsl --install --from-file nixos.wsl --name core --location D:\WSL\core
   wsl -d core
   ```

2. 在默认 `nixos` 会话中临时拉起 `git`、克隆仓库并首次切换为 `.#core`：

   ```sh
   nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c \
     git clone https://github.com/uontabc/nixos-config.git /tmp/nixos-config
   sudo nixos-rebuild switch --flake /tmp/nixos-config#core
   ```

3. 在 PowerShell 中重启 WSL 使默认用户 `uontabc` 与主机名 `core` 生效，随后把仓库放到 `~/nixos-config`（供 `nh` 默认读取）：

   ```powershell
   wsl --shutdown
   wsl -d core
   ```

   ```sh
   git clone https://github.com/uontabc/nixos-config.git ~/nixos-config
   ```

### 从原 `onyx` 直接迁移

```sh
cd ~/nixos-config
git pull
sudo nixos-rebuild switch --flake .#core
```

完成后在 PowerShell 执行 `wsl --shutdown` 使新主机名 `core` 生效，日常更新直接用 `nh os switch`（自动按主机名匹配 `.#core`）。

## Niri 常用快捷键

- `Mod+T` / `Mod+Return`：Ghostty 终端
- `Mod+E`：Yazi 文件管理器（在 Ghostty 中启动）
- `Mod+D`：Fuzzel 应用启动器
- `Mod+L`：Swaylock 锁屏
- `Mod+Q`：关闭窗口；`Mod+F`：全屏；`Mod+Shift+F`：列最大化
- `Mod+O` / `Mod+Grave`：工作区总览
- `Mod+方向键` / `Mod+Shift+方向键`：切换 / 移动列与窗口
- `Mod+1..9` / `Mod+Shift+1..9`：切换 / 移动列到工作区
- `Print` / `Shift+Print` / `Ctrl+Print`：原生截图 / 截屏 / 截窗
- `Mod+Shift+E` / `Ctrl+Alt+Delete`：退出 Niri
