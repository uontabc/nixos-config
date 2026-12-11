# nixos-config

面向双主机的选项驱动 NixOS + Home Manager 配置仓库：已移除 `NixOS-WorkCloud`、`nix-maid`、`import-tree`、`presets.nix`、`impermanence`、`nix-cachyos-kernel` 与 KDE Plasma。

## 主机

| 主机 | 原名称 | 用途 |
| --- | --- | --- |
| `studio` | `NixOS-WorkTable` | 桌面主力机：`nixpkgs` 默认内核 + 开源 NVIDIA 独显模块、`disko` + Btrfs 每次开机重置 `@root` + `preservation`、Niri（`niri-flake`）+ Ashell + greetd |
| `core` | `onyx` | WSL 开发环境（`nixos-wsl`、镜像代理、Docker、Pi） |

## 目录结构

```text
nixos-config/
├── flake.nix                  # Flake 输入与轻量 flake-parts 入口
├── flake.lock
├── assets/themes/bluney/      # Bluney Light 调色板与静态主题文件
├── hosts/
│   ├── studio/                # default.nix（my.* 开关）、disko.nix、hardware.nix
│   └── core/                  # WSL 主机配置
├── modules/
│   ├── core/                  # 汇总导入、nix/nh、my.theme、locale、users/HM、boot、dev
│   ├── hardware/              # amd、nvidia、btrfs-persist（rollback-root + preservation）
│   ├── desktop/               # common（PipeWire/字体/Fcitx5/Portals）、greetd、niri、apps、gaming
│   └── services/              # docker、pi、virt
├── home/
│   ├── common.nix             # studio 与 core 共享用户配置（Zsh/Git/Starship/btop/Fastfetch/Neovim/Yazi）
│   └── desktop/               # Niri（programs.niri.settings）、Ashell、Ghostty/Fuzzel/Swaylock、GTK、Fcitx5、VS Code
├── overlays/                  # default.nix 单入口（custom packages + QQ Wayland IME 包装）
└── templates/                 # Python、Rust、C++ 独立 devShell 模板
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
