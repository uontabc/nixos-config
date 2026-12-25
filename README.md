# nixos-config

[![CI](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml)
[![Update Flake Lock](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml)
![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Determinate%20Nix-5277C3)
![Shell](https://img.shields.io/badge/Shell-Mandara%20%2B%20Niri-fe8019)
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

基于 Flake、`flake-parts`、Determinate Nix 与 Home Manager 的 NixOS 桌面配置：以 **Niri + [Mandara Shell](https://github.com/theHamdiz/mandara)** 为核心桌面环境（涵盖 Mandara Login 登录界面、原生锁屏、启动器、剪贴板、通知/OSD、GPU 壁纸引擎、截图 OCR 与 NVENC 录屏），并配合 **Gruvbox Dark** 基线配色与开箱即用的终端/开发/游戏/多媒体工作流。

## 主机概览

| 主机 | 定位 | 核心形态 | `stateVersion` |
| --- | --- | --- | --- |
| **`cocoa`** | 物理机桌面工作站 | Limine（支持 Secure Boot）、LUKS2 + TPM2、Btrfs 无状态根 + `preservation` + `btrbk`、AMD + NVIDIA（含 VA-API 硬解）、Mandara Login → `niri` + Mandara Shell、Nushell + Atuin、KVM/VFIO、Steam + Gamescope | `26.11` |

- **二进制缓存**（除官方源外）：`install.determinate.systems`（Determinate Nix）、`cache.numtide.com`（`llm-agents.nix`）、`uontabc.cachix.org`（[bay-browser.nix](https://github.com/uontabc/bay-browser.nix)、`fcitx5-themes-candlelight`、`fcitx5-rime-wanxiang`）、`mandara.cachix.org`（[Mandara Shell](https://github.com/theHamdiz/mandara)）。
- **CI 策略**：`push`/`PR` 跑快速校验（`flake check --no-build`、`nixfmt`、`formatMount`、NixOS/Home Manager/Nixvim 零警告）；完整系统构建通过手动触发 `ci.yml` 或每日 `update-flake.yml` 执行。

## 桌面与系统特性

- **Mandara Shell 一体化桌面**：顶栏/侧栏、通知中心、OSD、应用启动器、剪贴板历史、Polkit 认证代理、原生锁屏（`mandara-lock` PAM）、Mandara Login 登录界面、GPU 壁纸引擎与取色器，内置 `gpu-screen-recorder`（NVENC 硬编录屏）、`ffmpeg`（视频壁纸转码）、`restic`（备份插件）、`ddcutil`（外接屏 DDC/CI 亮度）与 `Alexandria`/`Cairo` 锁屏时钟字体。
- **硬件与日常保障**：`nvidia-vaapi-driver` + `NVD_BACKEND=direct` 硬解、`services.fstrim` 定期 SSD TRIM、`systemd-oomd`（防止 16 GiB 内存编译卡死）、外接屏/电源合盖不休眠（`logind` 规则）、WirePlumber 蓝牙高音质编解码（SBC-XQ / mSBC）、`playerctld` 活跃播放器追踪。
- **开箱即用的应用体验**：Nautilus + Sushi 空格 Quick Look 与视频/WebP/PDF 缩略图、mpv（`uosc` 现代界面 + `thumbfast` 进度条缩略图预览 + 中英字幕优先）、Zathura、GTK4 `pwvucontrol`、`qalculate-gtk`、`gnome-disk-utility`、`baobab`、`nm-connection-editor`；游戏支持 Steam + GameMode + Gamescope + MangoHud + Protontricks。
- **终端与开发体验**：Ghostty（`IosevkaTerm Nerd Font Mono`、单实例秒开、分屏缩放）、Nushell + `nix-your-shell` + Carapace + Starship（多语言 + direnv）+ Atuin（目录优先模糊历史）+ Zoxide + Fzf、Yazi（`full-border` / `git` / `smart-enter` / `glow` / `mount` / `jump-to-char` 插件）、Git + Delta（分栏 Gruvbox 高亮）+ `git dft`（Difftastic 语法级 diff）、Nixvim（`nixd` 等 LSP + Snacks 仪表盘）、Antigravity Agent 开箱配置（`agy-fast` 插件 + `mcp-nixos` / `context7` / `deepwiki` MCP、全局规则 `GEMINI.md` 与 `nixos-config` / `mandara-niri` / `nix-review` Skills），以及 `deadnix`/`statix`/`nix-inspect`/`nix-melt`/`nix-diff`/`dix`/`nvd`/`nix-tree`/`dust`/`duf`/`procs`/`sd`/`yq-go`/`tokei`/`hyperfine`/`tealdeer` 等现代 CLI 与硬件诊断工具。

## 目录结构

```text
.
├── .github/workflows/          # ci.yml（校验/手动构建）、update-flake.yml（每日更新）、cache-packages.yml（Cachix 推送）
├── flake.nix                   # Flake 输入、vaultix、nixosConfigurations、packages、checks、apps、devShells
├── hosts/cocoa/                # default.nix、disko.nix、hardware.nix
├── modules/
│   ├── core/                   # default.nix、boot.nix、dev.nix、secrets.nix、theme.nix
│   ├── hardware/               # default.nix、amd.nix、nvidia.nix、btrfs-persist.nix
│   ├── desktop/                # default.nix、fonts.nix、input-method.nix、mandara.nix、niri.nix、apps.nix、gaming.nix
│   ├── services/               # default.nix、virt.nix
│   └── home/
│       ├── *.nix               # default.nix、writable-config.nix、shell.nix、git.nix、yazi.nix、tools.nix、agent.nix
│       ├── agent/              # GEMINI.md、skills/{nixos-config,mandara-niri,nix-review}/SKILL.md
│       ├── neovim/             # default.nix、lsp.nix、ui.nix、dashboard-banner.nix、keymaps.nix
│       └── desktop/            # default.nix、niri.nix、mandara.nix、session.nix、terminal.nix、theme.nix、fcitx5.nix、apps.nix、vscode.nix
└── overlays/default.nix        # fcitx5-themes-candlelight、fcitx5-rime-wanxiang
```

## 常用命令

```sh
git add -N .                                             # 新增 .nix 文件先纳入 Git 跟踪
nix flake lock --update-input mandara --update-input agy-fast  # 仅锁定/更新 Mandara 与 agy-fast
nix fmt                                                  # 格式化全部 .nix 文件
deadnix && statix check                                  # 静态检查死代码与 Nix 反模式
nix flake check --no-build                               # 校验 Flake 输出
nix build --no-link .#checks.x86_64-linux.formatting     # 运行 nixfmt --check

nh os test                                               # 临时激活测试（重启回退）
nh os switch                                             # 切换并设为默认启动项
nh os boot                                               # 仅写入下次启动项
nh clean all --keep 5                                    # 清理旧 generation
dix last                                                 # 对比最近两次系统 generation 包变化（或 dix diff / nvd diff）
nix-melt                                                 # TUI 浏览 flake.lock 依赖树
nix-inspect                                              # TUI 检查 Nix 配置与表达式
nix-diff <drvA> <drvB>                                   # 对比两个 Derivation 的构建差异
```

- **开发 Shell**：`nix develop`（别名 `dev`，由 `nix-your-shell` 自动保持在 Nushell 中）
- **项目模板**：直接使用官方模板 `nix flake init -t templates#<name>`（如 `templates#rust`）
- **临时运行**：`, <command>`（`nix-index-database` + `comma`）
- **数据备份**：`btrbk` 每小时快照 `@persist` 至 `/btrfs/@snapshots`（留存 `24h 7d`，自动跳过 `Downloads`/`Videos`/`Steam`/`Trash`/缓存子卷）；`@root` 每次启动重置为 `@root-blank`

## Mandara Shell 使用说明

- **首次初始化 Niri 联动**：首次登录 Niri 后在终端运行一次 `mandara setup`（**不要加 `--autostart`**，因 `systemd.user.services.mandara` 已随 `graphical-session.target` 自动启动）。Niri 已通过 `include optional=true "~/.config/mandara/generated/niri.kdl"` 挂载 Mandara 生成的图层与边框规则。
- **可视化自定义**：按 **`Mod+,`**（或运行 `mandara studio`）打开 **Mandara Studio**，可实时调整顶栏布局、Looks 主题、壁纸与幻灯片、桌面小组件、插件权限、锁屏与登录界面。`programs.mandara.settings` 保持留空，所有修改均直接保存在 `~/.config/mandara`（登录界面配置保存在 `/etc/mandara`），且已纳入 `btrfs-persist.nix` 持久化，重启不丢失。
- **壁纸与深浅切换**：将壁纸放入 `~/Pictures/Wallpapers`，按 **`Mod+W`** 打开壁纸选择器，按 **`Mod+Shift+W`** 一键切换深色 / 浅色（`gtk-{3,4}.0/settings.ini` 已设为可写，方便 Mandara 实时同步 GTK 应用明暗）。
- **锁屏与休眠**：`Mod+L`（`loginctl lock-session`）及合盖/休眠前锁定由 Mandara 原生接管；`swayidle` 负责 5 分钟空闲自动锁屏与 7 分钟熄屏（若后续在 Studio 中开启 Mandara 内置 Idle 定时器，可关闭 `services.swayidle` 避免重复定时）。
- **更新 Mandara**：因由 Nix Flake 管理，请勿使用 Studio 内置自更新，改用 `nix flake update mandara && nh os switch`。

> 自定义 Neovim 首页插画：放入 `~/Pictures/nvim-dashboard.{png,jpg,jpeg,webp,avif,svg}` 即可覆盖内置富士山 SVG。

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
  --option extra-substituters "https://install.determinate.systems https://cache.numtide.com https://uontabc.cachix.org https://mandara.cachix.org" \
  --option extra-trusted-public-keys "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY= mandara.cachix.org-1:oOp26vScHzVwCDKAGScpvgPFE8r06UQpDyCdA5u1gh8="
```

#### 8. 重启并验证

```sh
cd / && sudo umount -R /mnt && sudo cryptsetup close cryptroot && sudo reboot
```

拔掉 U 盘，首次开机输入 LUKS2 恢复密码并在 **Mandara Login** 选择 Niri 登录，然后核对：

```sh
findmnt / /boot /nix /persist /var/log /btrfs
ls -l /dev/tpmrm0
systemctl status btrbk-persist.timer libvirt-defaults
systemctl --user status mandara.service
mandara setup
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
<summary>Niri、Mandara 与 Ghostty（Neovim 内按 <code>Space ?</code> 搜索全部键位）</summary>

### Niri 与 Mandara

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Mod+T` / `Mod+Return` | Ghostty 终端 | `Mod+方向键` | 切换列 / 窗口焦点 |
| `Mod+E` | Ghostty + Yazi | `Mod+Shift+方向键` | 移动列 / 窗口 |
| `Mod+D` / `Mod+V` | Mandara 启动器 / 剪贴板 | `Mod+Ctrl+Left/Right` | 切换显示器（加 `Shift` 移列） |
| `Mod+W` / `Mod+Shift+W` | 壁纸选择器 / 切换深浅 | `Mod+Page_Up/Down`（加 `Shift` 移列）/ `Mod+滚轮` | 切换工作区 |
| `Mod+Shift+S` / `Mod+Shift+R` | Mandara 截图（含标注/OCR）/ NVENC 录屏 | `Mod+1..9` / `Mod+Shift+1..9` | 切换 / 移列到工作区 1–9 |
| `Mod+Shift+C` / `Mod+Shift+N` | 取色器 / 护眼夜览开关 | `Mod+R` / `Mod+C` | 预设列宽（50/70/85%）/ 居中 |
| `Mod+,` | 打开 Mandara Studio | `Mod+-` / `Mod+=` | 列宽 ±10%（加 `Ctrl` 调高度） |
| `Mod+L` / `Mod+Q` | Mandara 锁屏 / 关闭窗口 | `Mod+[` / `Mod+]` | 合并或移出左 / 右窗口 |
| `Mod+F` / `Mod+Shift+F` | 全屏 / 最大化列 | `Print` / `Shift+` / `Ctrl+` | Niri 区域 / 全屏 / 窗口截图 |
| `Mod+O` / `Mod+Grave` | 工作区总览 | `Mod+Space` / `Mod+Shift+Space` | 平铺浮动焦点 / 切换浮动 |
| `Mod+Shift+E` / `Ctrl+Alt+Delete` | Mandara 电源会话菜单 / 紧急退出 Niri | `Mod+Tab` / `Mod+Shift+/` | 上一窗口 / Niri 快捷键浮层 |

### Ghostty

| 快捷键 | 功能 |
| --- | --- |
| `Ctrl+Shift+O` / `Ctrl+Shift+E` | 向右 / 向下新建分屏 |
| `Ctrl+Alt+H/J/K/L` 或 `Ctrl+Alt+方向键` | 切换分屏焦点（`Ctrl+Alt+Tab` 循环） |
| `Ctrl+Alt+Shift+方向键` | 调整当前分屏大小 |
| `Ctrl+Shift+Enter` | 缩放 / 还原当前分屏 |
| `Ctrl+Shift+T` / `Ctrl+Tab` | 新建标签页 / 切换标签页（加 `Shift` 上一页） |

### Yazi 与 Shell

| 快捷键 | 功能 |
| --- | --- |
| `y`（Nushell） | 启动 Yazi 并在退出时切换当前目录 |
| `l` / `f` / `M`（Yazi 内） | `smart-enter` 进入或打开 / `jump-to-char` 快速跳转 / 挂载管理 |
| `Ctrl+R` / `↑`（Nushell） | Atuin 模糊历史搜索 / 当前目录优先历史 |
| `git dft` | Difftastic 语法级 diff（普通 `git diff` 使用 Delta 分栏高亮） |

</details>

## 许可证

本仓库原创配置采用 **MIT + NO CLAUDE License (`MITNC-1.0` / `LicenseRef-MITNC-1.0`)**，完整条款见 [LICENSE](LICENSE)。上游 Flake 输入与第三方软件包遵循各自原有协议。
