# nixos-config

[![CI](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml)
[![Update Flake Lock](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml)
![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Determinate%20Nix-5277C3)
![Theme](https://img.shields.io/badge/Theme-Matugen%20%2B%20Gruvbox-fe8019)
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

基于 Flake、`flake-parts`、Determinate Nix 与 Home Manager 的 NixOS 桌面配置，支持 **Matugen 4 + `awww` 壁纸实时取色与热切换**（默认回退为 **Gruvbox Dark**）。

## 主机概览

| 主机 | 定位 | 核心形态 | `stateVersion` |
| --- | --- | --- | --- |
| **`cocoa`** | 物理机桌面工作站 | Limine（支持 Secure Boot）、LUKS2 + TPM2、Btrfs 无状态根 + `preservation` + `btrbk`、AMD + NVIDIA、`greetd` → `niri`、`awww` + Matugen 动态配色、Nushell、KVM/VFIO | `26.11` |

- **二进制缓存**（除官方源外）：`install.determinate.systems`（Determinate Nix）、`cache.numtide.com`（`llm-agents.nix`）、`uontabc.cachix.org`（[bay-browser.nix](https://github.com/uontabc/bay-browser.nix)、`fcitx5-themes-candlelight`、`fcitx5-rime-wanxiang`）。
- **CI 策略**：`push`/`PR` 仅跑快速校验（`flake check --no-build`、`nixfmt`、`formatMount`、零警告）；完整构建与 `dynamic-theme` 校验通过手动触发 `ci.yml` 或每日 `update-flake.yml` 执行。

## 目录结构

```text
.
├── .github/workflows/          # ci.yml（校验/手动构建）、update-flake.yml（每日更新）、cache-packages.yml（Cachix 推送）
├── flake.nix                   # Flake 输入、vaultix、nixosConfigurations、packages、checks、apps、devShells、templates
├── hosts/cocoa/                # default.nix、disko.nix、hardware.nix
├── modules/
│   ├── core/                   # default.nix、boot.nix、dev.nix、secrets.nix、theme.nix
│   ├── hardware/               # default.nix、amd.nix、nvidia.nix、btrfs-persist.nix
│   ├── desktop/                # default.nix、fonts.nix、input-method.nix、greetd.nix、niri.nix、apps.nix、gaming.nix
│   ├── services/               # default.nix、virt.nix
│   └── home/
│       ├── *.nix               # default.nix、writable-config.nix、shell.nix、git.nix、yazi.nix、tools.nix
│       ├── theme/              # default.nix、templates.nix、script.nix（awww + Matugen 4 与 theme-switch）
│       ├── neovim/             # default.nix、lsp.nix、ui.nix、keymaps.nix
│       └── desktop/            # default.nix、niri.nix、bar.nix、launcher.nix、session.nix、terminal.nix、theme.nix、fcitx5.nix、apps.nix、vscode.nix
├── overlays/default.nix        # fcitx5-themes-candlelight、fcitx5-rime-wanxiang
└── templates/{rust,cpp}/       # 独立项目 devShell 模板
```

## 常用命令

```sh
git add -N .                                             # 新增 .nix 文件先纳入 Git 跟踪
nix fmt                                                  # 格式化全部 .nix 文件
nix flake check --no-build                               # 校验 Flake 输出
nix build --no-link .#checks.x86_64-linux.formatting     # 运行 nixfmt --check
nix build --no-link .#checks.x86_64-linux.dynamic-theme  # 校验 Matugen 渲染与 KDL/TOML/JSON/Lua

nh os test                                               # 临时激活测试（重启回退）
nh os switch                                             # 切换并设为默认启动项
nh os boot                                               # 仅写入下次启动项
nh clean all --keep 5                                    # 清理旧 generation
```

- **开发 Shell**：`nix develop`（别名 `dev`）、`nix develop .#rust` / `.#cpp`
- **项目模板**：`nix flake init -t github:uontabc/nixos-config#rust`（或 `#cpp`）
- **临时运行**：`, <command>`（`nix-index-database` + `comma`）
- **数据备份**：`btrbk` 每小时快照 `@persist` 至 `/btrfs/@snapshots`；`@root` 每次启动重置为 `@root-blank`

## 动态主题

将壁纸放入 `~/Pictures/Wallpapers`（状态持久化于 `~/.local/state/theme`，重启自动恢复，`nh os switch` 后自动 `--sync` 保留）：

- **`Mod+W`**：打开 Vicinae 壁纸选择器（右侧大图预览；`Enter` 应用、`Alt+D` 深色、`Alt+L` 浅色、`Alt+R` 随机、`Alt+X` 重置默认）
- **`Mod+Shift+W`**：一键切换深色 / 浅色（无壁纸时在 Gruvbox Dark / Light 间切换）
- **联动范围**：Niri、Ashell、Vicinae、Ghostty、GTK 3/4、Qt 5/6、Tela 图标、Swaylock、Fcitx5、Yazi、Zathura、btop、Starship、Nushell、Fastfetch、Neovim（`mini.base16` + `SIGUSR1` 热重载）、VS Code（`settings.json` 原子合并）

```sh
theme-switch ~/Pictures/Wallpapers/foo.png     # 应用指定壁纸
theme-switch --random                          # 随机切换
theme-switch --toggle-mode                     # 切换深/浅色
theme-switch --mode light --scheme vibrant     # 指定模式与风格（tonal-spot|fidelity|content|vibrant|expressive|neutral|monochrome|rainbow|fruit-salad|smart）
theme-switch --color "#83a598"                 # 从纯色生成配色
theme-switch --reset                           # 重置为默认 Gruvbox Dark
theme-switch --status                          # 查看当前状态
```

> 自定义 Neovim 首页插画：放入 `~/Pictures/nvim-dashboard.{png,jpg,jpeg,webp,avif,svg}` 即可覆盖动态富士山 SVG。

## 系统部署

### `cocoa`（Live ISO 同盘双系统：Disko + LUKS2 + TPM2 + Secure Boot）

> [!WARNING]
> [hosts/cocoa/disko.nix](hosts/cocoa/disko.nix) 为**分区级 Disko**（`destroy = false`，仅操作 `NIXBOOT` 和 `NIXLUKS`），不会改动 Windows 分区；执行时务必用 `--mode format,mount`。若 Windows 开启了 BitLocker，启用 Secure Boot 前先暂停保护或备好 48 位恢复密钥。

#### 1. 准备空间、BIOS 与联网

- **Windows**：磁盘管理压缩卷留出**未分配空间**（勿格式化）；有 BitLocker 先备份恢复密钥。
- **BIOS**：开启 UEFI（关 CSM）、AMD-V/IOMMU、TPM 2.0/fTPM；**先关 Secure Boot**（第 9 步再开启）。
- **Live ISO 联网并核对时间**：

```sh
# 有线通常自动连通；Wi-Fi（Graphical ISO 用 nmcli/nmtui，Minimal ISO 用 wpa_supplicant + wpa_cli）：
nmcli device wifi list
nmcli device wifi connect "<SSID>" --ask

ping -c 2 github.com
timedatectl status
```

#### 2. 在未分配空间新建 `NIXBOOT` 与 `NIXLUKS`

`sgdisk -n 0:0:...` 仅从最大未分配空间分配，不会动已有分区：

```sh
lsblk -o NAME,SIZE,MODEL,PARTLABEL,FSTYPE,MOUNTPOINTS
DISK="/dev/nvme0n1"   # 替换为实际磁盘

sudo sgdisk -p "$DISK"
sudo sgdisk -n 0:0:+2G -t 0:ef00 -c 0:NIXBOOT "$DISK"
sudo sgdisk -n 0:0:0   -t 0:8309 -c 0:NIXLUKS "$DISK"
sudo partprobe "$DISK" && sudo udevadm settle

# 核对：仅新增这两个分区且 FSTYPE 为空
ls -l /dev/disk/by-partlabel/
lsblk -o NAME,SIZE,PARTLABEL,FSTYPE "$DISK"
```

> 同分区重装时，先卸载并关闭 `cryptroot`，执行 `sudo wipefs -a /dev/disk/by-partlabel/NIXBOOT /dev/disk/by-partlabel/NIXLUKS` 后直跳第 3 步。

#### 3. 克隆仓库并执行分区级 Disko

过程中会要求输入两次 **LUKS2 强恢复密码**（刷 BIOS / TPM 重置时兜底）：

```sh
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c \
  git clone https://github.com/uontabc/nixos-config.git /tmp/nixos-config
cd /tmp/nixos-config

sudo nix --extra-experimental-features "nix-command flakes" run .#disko -- \
  --mode format,mount ./hosts/cocoa/disko.nix

# 核对（缺少 @root-blank 会导致重启时 initrd rollback-root 拒绝启动）
sudo cryptsetup status cryptroot            # active，含 discards / no_read_workqueue / no_write_workqueue
findmnt -R /mnt                           # 含 /、/boot、/nix、/persist、/var/log
sudo btrfs subvolume list /mnt            # 含 @root、@root-blank、@nix、@persist、@snapshots、@log
```

#### 4. 写入持久化用户密码

因启用无状态根且 `users.mutableUsers = false`，须提前写入密码哈希：

```sh
sudo install -d -m 0700 /mnt/persist/secrets
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#mkpasswd -c \
  mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
sudo chmod 0600 /mnt/persist/secrets/password
sudo ls -l /mnt/persist/secrets/password
```

#### 5. 生成并检查 `hardware.nix`

挂载与 LUKS 已由 `disko.nix` 声明，必须带 `--no-filesystems`：

```sh
sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/cocoa/hardware.nix
cat ./hosts/cocoa/hardware.nix
```

确认无 `fileSystems` / `boot.initrd.luks.devices`，且 `boot.initrd.availableKernelModules` 含本机磁盘驱动。

#### 6. 复制配置至持久化目录

```sh
sudo install -d -m 0755 /mnt/persist/home/uontabc
sudo cp -a /tmp/nixos-config /mnt/persist/home/uontabc/nixos-config
sudo chown -R 1000:100 /mnt/persist/home/uontabc
```

#### 7. 安装系统

```sh
cd /mnt/persist/home/uontabc/nixos-config
sudo nixos-install --no-root-passwd --root /mnt --flake .#cocoa \
  --option extra-substituters "https://install.determinate.systems https://cache.numtide.com https://uontabc.cachix.org" \
  --option extra-trusted-public-keys "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY="
```

#### 8. 重启并验证

```sh
cd / && sudo umount -R /mnt && sudo cryptsetup close cryptroot && sudo reboot
```

拔掉 U 盘，首次开机输入 LUKS2 恢复密码并在 `tuigreet` 登录 Niri，然后核对：

```sh
findmnt / /boot /nix /persist /var/log /btrfs
ls -l /dev/tpmrm0
systemctl status btrbk-persist.timer libvirt-defaults
```

#### 9. 开启 Limine Secure Boot 并绑定 TPM2（严格按顺序）

> [!IMPORTANT]
> **必须先开启 Secure Boot 再绑定 TPM2**（导入密钥与开启 Secure Boot 会改变 PCR 7）。

1. **Secure Boot（`sbctl` + Limine）**：
   - 有 BitLocker 的 Windows 先暂停保护；执行 `sudo sbctl create-keys`（持久化于 `/var/lib/sbctl`）。
   - 进 BIOS 将 Secure Boot 设为 **Setup Mode**，回到 NixOS 执行 `sudo sbctl enroll-keys --microsoft`（需要主板 Option ROM 证书时追加 `--firmware-builtin`）。
   - 在 `hosts/cocoa/default.nix` 设 `my.boot.secureBoot.enable = true`，重建并校验签名：
     ```sh
     nh os switch
     sudo sbctl verify /boot/efi/limine/BOOTX64.EFI
     ```
   - 进 BIOS 开启 **Secure Boot**，开机后用 `sudo sbctl status` 确认已启用（Windows 进一次系统即可恢复 BitLocker）。

2. **绑定 TPM2 解锁 LUKS2**：
   ```sh
   # 方式 A：无 PIN 自动解锁
   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/NIXLUKS
   # 方式 B：TPM2 + 短 PIN（可选，替代上一条）
   # sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 --tpm2-with-pin=yes /dev/disk/by-partlabel/NIXLUKS

   # 强烈建议离线保存应急恢复密钥，并核对槽位
   sudo systemd-cryptenroll --recovery-key /dev/disk/by-partlabel/NIXLUKS
   sudo cryptsetup luksDump /dev/disk/by-partlabel/NIXLUKS
   ```
   刷 BIOS 后若 PCR 7 变化，先用恢复密码开机再重绑：
   ```sh
   sudo systemd-cryptenroll --wipe-slot=tpm2 /dev/disk/by-partlabel/NIXLUKS
   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/NIXLUKS
   ```

<details>
<summary>按需配置：Limine 引导 Windows / 救援挂载 / Vaultix / Git SSH 签名</summary>

- **Limine 引导 Windows**：在 `hosts/cocoa/default.nix` 配置 `my.boot.extraEntries`（`PARTUUID` 用 `lsblk -o NAME,PARTUUID,PARTLABEL,FSTYPE` 查）：
  ```nix
  my.boot.extraEntries = ''
    /Windows
      protocol: efi
      path: guid(<WINDOWS_ESP_PARTUUID>):/EFI/Microsoft/Boot/bootmgfw.efi
  '';
  ```
  若 BitLocker 链式启动触发恢复密钥提示，改用 `protocol: efi_boot_entry` + `entry: Windows Boot Manager`（以 `efibootmgr` 为准）。
- **Windows 双系统时钟同步**：NixOS 硬件时钟使用 UTC，在 Windows 管理员终端执行 `reg add HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation /v RealTimeIsUniversal /t REG_DWORD /d 1 /f` 即可避免双系统 8 小时偏移。
- **Live ISO 救援挂载**：`sudo nix --extra-experimental-features "nix-command flakes" run .#disko -- --mode mount ./hosts/cocoa/disko.nix`。
- **Vaultix**：在 `flake.nix` 设置 `flake.vaultix.identity` → 主机导入 `inputs.vaultix.nixosModules.default` 并配 `vaultix.settings.hostPubkey` → 用 `nix run .#vaultix.app.x86_64-linux.{edit,renc}` 维护密文；声明 `vaultix.secrets."user-password"` 与 `vaultix.beforeUserborn = [ "user-password" ]` 可接管用户密码。
- **Git SSH 签名**：设置 `my.user.sshSigningKey`（密钥路径或 `ssh-*` / `sk-ssh-*` / `ecdsa-sha2-*` / `sk-ecdsa-sha2-*` 内联公钥；内联公钥自动生成 `allowed_signers`）。

</details>

## 快捷键速查

<details>
<summary>Niri 与 Ghostty（Neovim 内按 <code>Space ?</code> 搜索全部键位）</summary>

### Niri

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Mod+T` / `Mod+Return` | Ghostty 终端 | `Mod+方向键` | 切换列 / 窗口焦点 |
| `Mod+E` | Ghostty + Yazi | `Mod+Shift+方向键` | 移动列 / 窗口 |
| `Mod+D` / `Mod+V` | Vicinae 启动器 / 剪贴板 | `Mod+Ctrl+Left/Right` | 切换显示器（加 `Shift` 移列） |
| `Mod+W` / `Mod+Shift+W` | 壁纸选择器 / 切换深浅 | `Mod+Page_Up/Down`（加 `Shift` 移列）/ `Mod+滚轮` | 切换工作区 |
| `Mod+L` / `Mod+Q` | 锁屏 / 关闭窗口 | `Mod+1..9` / `Mod+Shift+1..9` | 切换 / 移列到工作区 1–9 |
| `Mod+F` / `Mod+Shift+F` | 全屏 / 最大化列 | `Mod+R` / `Mod+C` | 预设列宽（50/70/85%）/ 居中 |
| `Mod+O` / `Mod+Grave` | 工作区总览 | `Mod+-` / `Mod+=` | 列宽 ±10%（加 `Ctrl` 调高度） |
| `Mod+Space` / `Mod+Shift+Space` | 平铺浮动焦点 / 切换浮动 | `Mod+[` / `Mod+]` | 合并或移出左 / 右窗口 |
| `Mod+Tab` / `Mod+Shift+/` | 上一窗口 / 快捷键浮层 | `Print` / `Shift+` / `Ctrl+` | 区域 / 全屏 / 窗口截图 |
| `Mod+Shift+E` / `Ctrl+Alt+Delete` | 退出 Niri 会话 | — | — |

### Ghostty

| 快捷键 | 功能 |
| --- | --- |
| `Ctrl+Shift+O` / `Ctrl+Shift+E` | 向右 / 向下新建分屏 |
| `Ctrl+Alt+H/J/K/L` 或 `Ctrl+Alt+方向键` | 切换分屏焦点（`Ctrl+Alt+Tab` 循环） |
| `Ctrl+Shift+Enter` | 缩放 / 还原当前分屏 |
| `Ctrl+Shift+T` / `Ctrl+Tab` | 新建标签页 / 切换标签页（加 `Shift` 上一页） |

</details>

## 许可证

本仓库原创配置采用 **MIT + NO CLAUDE License (`MITNC-1.0` / `LicenseRef-MITNC-1.0`)**，完整条款见 [LICENSE](LICENSE)。上游 Flake 输入与第三方软件包遵循各自原有协议。
