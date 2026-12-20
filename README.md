# nixos-config

[![CI](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml)
[![Update Flake Lock](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml)
![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Lix-7aa2f7)
![Theme](https://img.shields.io/badge/Theme-GitHub%20Light-0969da)

基于 Flake、`flake-parts`、Lix 与 Home Manager 的双主机 NixOS 配置，统一使用 **GitHub Light Default** 主题与模块化结构。

## 主机概览

| 主机 | 定位 | 核心形态 | `stateVersion` |
| --- | --- | --- | --- |
| **`studio`** | 物理机桌面工作站 | AMD + NVIDIA 开源驱动、Btrfs 无状态根 + `preservation` + `btrbk`、`greetd` → `niri` Wayland 桌面、KVM/VFIO | `26.11` |
| **`core`** | Windows WSL 开发环境 | `nixos-wsl`、Windows GPU 桥接、WSLg 剪贴板、Zsh + Nixvim + Zellij 纯 CLI 工作流 | `26.05` |

二进制缓存除官方源外还启用了 `https://cache.numtide.com`（`llm-agents.nix`）与 `https://uontabc.cachix.org`（[bay-browser.nix](https://github.com/uontabc/bay-browser.nix)、`fcitx5-themes-candlelight`）。

## 目录结构

```text
.
├── .github/workflows/          # ci.yml（push/PR 校验与双机构建）、update-flake.yml（每日更新）、cache-packages.yml
├── flake.nix                   # Flake 输入、vaultix、nixosConfigurations、packages、checks、apps、devShells、templates
├── hosts/
│   ├── studio/                 # default.nix、disko.nix、hardware.nix
│   └── core/                   # default.nix（NixOS-WSL）
├── modules/
│   ├── core/                   # default.nix、boot.nix、dev.nix、secrets.nix、theme.nix
│   ├── hardware/               # default.nix、amd.nix、nvidia.nix、btrfs-persist.nix
│   ├── desktop/                # default.nix、fonts.nix、input-method.nix、greetd.nix、niri.nix、apps.nix、gaming.nix
│   ├── services/               # default.nix、virt.nix
│   └── home/
│       ├── *.nix               # default.nix、writable-config.nix、shell.nix、git.nix、yazi.nix、tools.nix
│       ├── neovim/             # default.nix、lsp.nix、ui.nix、keymaps.nix
│       └── desktop/            # default.nix、niri.nix、bar.nix、launcher.nix、session.nix、terminal.nix、theme.nix、fcitx5.nix、apps.nix、vscode.nix
├── overlays/default.nix        # fcitx5-themes-candlelight、QQ Wayland IME 包装
└── templates/{rust,cpp}/       # 独立项目 devShell 模板
```

## 常用命令

```sh
git add -N .                                             # 新增 .nix 文件后先纳入 Git 跟踪
nix fmt                                                  # 格式化全部 .nix 文件
nix flake check --no-build                               # 校验 Flake 输出
nix build --no-link .#checks.x86_64-linux.formatting     # 运行 nixfmt --check

nh os test                                               # 临时激活测试（重启回退）
nh os switch                                             # 切换并设为默认启动项
nh os boot                                               # 仅写入下次启动项
nh clean all --keep 5                                    # 清理旧 generation
```

- **开发 Shell**：`nix develop`（别名 `dev`）、`nix develop .#rust` / `.#cpp`
- **项目模板**：`nix flake init -t github:uontabc/nixos-config#rust`（或 `#cpp`）
- **临时运行命令**：`, <command>`（基于 `nix-index-database` + `comma`）
- **替换 Neovim 首页插画**：将图片放到 `~/Pictures/nvim-dashboard.{png,jpg,jpeg,webp,avif,svg}` 即可生效

## 系统部署

### `studio`（Live ISO 整盘安装）

> [!WARNING]
> `hosts/studio/disko.nix` 采用**整盘 GPT** 布局，执行 `disko --mode destroy,format,mount` 会彻底清空目标整盘。双系统机器请务必反复核对目标盘 ID，严禁误选 Windows 磁盘。

#### 1. BIOS 与 Live ISO 准备

- 在 BIOS 中启用 **UEFI**（关闭 CSM）、开启 **AMD-V / IOMMU**（供 KVM/VFIO），并**先关闭 Secure Boot**（首次安装使用 Limine 常规 UEFI 引导，进入系统后再按需开启 Limine + `sbctl` Secure Boot）。
- 从 NixOS Live ISO（Minimal 或 Graphical 均可）启动，确保联网并同步时间：

```sh
# 1) 有线网络一般自动连通；若用 Wi-Fi：
# - Graphical ISO（NetworkManager）：
nmcli device wifi list
nmcli device wifi connect "<SSID>" --ask      # 或直接运行 nmtui
# - Minimal ISO（wpa_supplicant）：
# sudo systemctl start wpa_supplicant
# wpa_cli                                     # 依次执行: add_network -> set_network 0 ssid "<SSID>" -> set_network 0 psk "<密码>" -> enable_network 0 -> quit

# 2) 验证网络与系统时间（避免 TLS 证书因时间偏差报错）
ping -c 2 github.com
timedatectl status
```

#### 2. 克隆配置并确认目标磁盘 ID

Live ISO 默认未预装 `git`，用临时 shell 拉取仓库到 `/tmp/nixos-config`：

```sh
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c \
  git clone https://github.com/uontabc/nixos-config.git /tmp/nixos-config
cd /tmp/nixos-config
```

查看磁盘列表并定位**目标整盘**（必须是整盘 ID，不能带 `-part1` 等分区后缀）：

```sh
lsblk -o NAME,SIZE,MODEL,TRAN,FSTYPE,MOUNTPOINTS
ls -l /dev/disk/by-id/
```

编辑 `hosts/studio/disko.nix`（如 `nano ./hosts/studio/disko.nix`），把 `device` 替换为核对后的整盘路径：

```nix
device = "/dev/disk/by-id/nvme-...";
```

#### 3. Disko 分区、建子卷并生成 `@root-blank` 快照

运行 Disko 自动分区、格式化 Btrfs、创建 `@root` / `@nix` / `@persist` / `@snapshots` / `@log` 子卷、拍摄只读空快照 `@root-blank` 并挂载到 `/mnt`：

```sh
sudo nix --extra-experimental-features "nix-command flakes" run .#disko -- \
  --mode destroy,format,mount ./hosts/studio/disko.nix
```

**务必核对挂载与快照**（若缺少 `@root-blank`，重启时 initrd 的 `rollback-root` 会拒绝启动）：

```sh
findmnt -R /mnt
sudo btrfs subvolume list /mnt
```

预期结果：
- `findmnt -R /mnt` 包含 `/mnt`（`@root`）、`/mnt/boot`（2G FAT32 ESP）、`/mnt/nix`（`@nix`）、`/mnt/persist`（`@persist`）、`/mnt/var/log`（`@log`）。
- `btrfs subvolume list /mnt` 包含 `@root`、`@root-blank`、`@nix`、`@persist`、`@snapshots`、`@log`。

#### 4. 写入持久化用户密码

`studio` 启用了无状态根且设置 `users.mutableUsers = false`，用户 `uontabc` 的密码哈希必须提前写入 `/mnt/persist/secrets/password`（Minimal ISO 未预装 `mkpasswd`，通过临时 shell 运行）：

```sh
sudo install -d -m 0700 /mnt/persist/secrets
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#mkpasswd -c \
  mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
sudo chmod 0600 /mnt/persist/secrets/password
sudo ls -l /mnt/persist/secrets/password   # 确认权限为 0600 且非空
```

#### 5. 生成并检查 `hosts/studio/hardware.nix`

文件系统挂载全部由 `disko.nix` 管理，因此生成硬件配置时必须带 `--no-filesystems`：

```sh
sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/studio/hardware.nix
cat ./hosts/studio/hardware.nix
```

确认文件中**不包含** `fileSystems` 定义，且 `boot.initrd.availableKernelModules` 包含本机 NVMe/磁盘控制器驱动。

#### 6. 将配置复制到持久化目录

因为每次重启都会重置 `@root`（`/tmp` 不会保留），必须在安装前把已修改好的仓库放到 `preservation` 持久化的 `~/nixos-config`（对应 `/mnt/persist/home/uontabc/nixos-config`，`uontabc` 的 UID/GID 为 `1000:100`）：

```sh
sudo install -d -m 0755 /mnt/persist/home/uontabc
sudo cp -a /tmp/nixos-config /mnt/persist/home/uontabc/nixos-config
sudo chown -R 1000:100 /mnt/persist/home/uontabc
```

#### 7. 执行 `nixos-install`

从持久化仓库目录执行安装，并附带自定义二进制缓存，避免首次安装本地编译自定义包：

```sh
cd /mnt/persist/home/uontabc/nixos-config
sudo nixos-install --no-root-passwd --root /mnt --flake .#studio \
  --option extra-substituters "https://cache.numtide.com https://uontabc.cachix.org" \
  --option extra-trusted-public-keys "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY="
```

#### 8. 重启与首次进入系统检查

```sh
sudo umount -R /mnt
sudo reboot
```

拔掉安装 U 盘，在 `tuigreet` 使用 `uontabc` 和第 4 步设置的密码登录进入 Niri 桌面，然后验证：

```sh
findmnt / /boot /nix /persist /var/log /btrfs
systemctl status btrbk-persist.timer libvirt-defaults
cd ~/nixos-config && git status   # 检查本地 hardware.nix / disko.nix 改动并按需提交
```

<details>
<summary>首次启动后按需开启：Secure Boot / 跨盘引导 Windows / Vaultix / Git SSH 签名</summary>

- **Secure Boot（Limine + `sbctl`）**：执行 `sudo sbctl create-keys`（密钥自动持久化在 `/var/lib/sbctl`）→ 进入 BIOS 将 Secure Boot 设为 Setup Mode → 执行 `sudo sbctl enroll-keys --microsoft` → 在 `hosts/studio/default.nix` 开启 `my.boot.secureBoot.enable = true` 并 `nh os switch` → 重启并在 BIOS 中启用 Secure Boot。
- **跨盘引导 Windows（Limine）**：用 `lsblk -o NAME,PARTUUID,FSTYPE` 找到 Windows ESP 分区的 `PARTUUID`，在 `hosts/studio/default.nix` 中配置 `my.boot.extraEntries`：
  ```nix
  my.boot.extraEntries = ''
    /Windows
      protocol: efi
      path: guid(<WINDOWS_ESP_PARTUUID>):/EFI/Microsoft/Boot/bootmgfw.efi
  '';
  ```
- **Vaultix（YubiKey / 多主机密钥）**：在 `flake.nix` 填入 `flake.vaultix.identity`（可加离线 `extraRecipients`）→ 目标主机导入 `inputs.vaultix.nixosModules.default` 并配置 `vaultix.settings.hostPubkey` → 使用 `nix run .#vaultix.app.x86_64-linux.edit` / `renc` 管理密文并提交 `secrets/cache/<host>/`；声明 `vaultix.secrets."user-password"` 与 `vaultix.beforeUserborn = [ "user-password" ]` 即可接管用户密码。
- **Git SSH 签名**：设置 `my.user.sshSigningKey`（支持密钥路径，或 `ssh-*` / `sk-ssh-*` / `ecdsa-sha2-*` 内联公钥并自动生成 `allowed_signers`）。

</details>

### `core`（Windows NixOS-WSL）

1. 从 [NixOS-WSL Releases](https://github.com/nix-community/NixOS-WSL/releases) 下载 `nixos.wsl`，在 PowerShell 导入并启动（目标目录需预先存在）：

```powershell
wsl --install --from-file nixos.wsl --name core --location D:\WSL\core
wsl -d core
```

2. 在初始 `nixos` 会话中切换至 `.#core`：

```sh
sudo nixos-rebuild switch --flake github:uontabc/nixos-config#core \
  --option extra-substituters "https://cache.numtide.com" \
  --option extra-trusted-public-keys "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
```

3. 在 PowerShell 重启 WSL 使默认用户 `uontabc` 与主机名 `core` 生效，再克隆仓库至 `~/nixos-config`：

```powershell
wsl --shutdown
wsl -d core
```

```sh
git clone https://github.com/uontabc/nixos-config.git ~/nixos-config
```

## 快捷键速查

<details>
<summary>Niri 与 Ghostty 快捷键</summary>

### Niri（`studio`）

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Mod+T` / `Mod+Return` | Ghostty 终端 | `Mod+方向键` | 切换列 / 窗口焦点 |
| `Mod+E` | Ghostty + Yazi | `Mod+Shift+方向键` | 移动列 / 窗口 |
| `Mod+D` / `Mod+V` | Fuzzel 启动器 / `cliphist` 剪贴板 | `Mod+Ctrl+Left` / `Right` | 切换显示器焦点 |
| `Mod+L` | Swaylock 锁屏 | `Mod+1..9` / `Mod+Shift+1..9` | 切换 / 移动列到工作区 1–9 |
| `Mod+Q` | 关闭窗口 | `Mod+R` / `Mod+C` | 切换预设列宽（50/70/85%）/ 居中列 |
| `Mod+F` / `Mod+Shift+F` | 全屏 / 最大化列 | `Mod+-` / `Mod+=` | 调列宽 ±10%（加 `Ctrl` 调高度） |
| `Mod+O` / `Mod+Grave` | 工作区总览 | `Mod+[` / `Mod+]` | 合并或移出左 / 右窗口 |
| `Mod+Space` / `Mod+Shift+Space` | 平铺浮动焦点 / 切换浮动 | `Print` / `Shift+Print` / `Ctrl+Print` | 区域 / 全屏 / 窗口截图 |
| `Mod+Shift+/` | 快捷键浮层 | `Mod+Shift+E` / `Ctrl+Alt+Delete` | 退出 Niri 会话 |

### Ghostty

| 快捷键 | 功能 |
| --- | --- |
| `Ctrl+Shift+O` / `Ctrl+Shift+E` | 向右 / 向下新建分屏 |
| `Ctrl+Alt+H/J/K/L` 或 `Ctrl+Alt+方向键` | 切换分屏焦点（`Ctrl+Alt+Tab` 循环） |
| `Ctrl+Shift+Enter` | 缩放 / 还原当前分屏 |
| `Ctrl+Shift+T` / `Ctrl+T` | 新建标签页 / 切换下一标签页 |

</details>
