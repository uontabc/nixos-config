# nixos-config

[![CI](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml)
[![Update Flake Lock](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml)
![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Determinate%20Nix-5277C3)
![Shell](https://img.shields.io/badge/Shell-Mandara%20%2B%20MangoWM-88c0d0)
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

基于 Flake、`flake-parts`、Determinate Nix 与 Home Manager 的 NixOS 桌面配置：以 **MangoWM + [Mandara Shell](https://github.com/theHamdiz/mandara)** 为核心桌面环境（含 Mandara Login 登录界面、原生窗口最小化/隐藏、滚动与多布局、原生锁屏、启动器、剪贴板、通知/OSD、GPU 壁纸引擎、截图 OCR 与 NVENC 录屏），配合 **Nord（Polar Night / Snow Storm）明/暗实时同步配色**、全功能 Nixvim IDE、现代 Nushell 终端栈与容器/虚拟化/游戏开箱体验。

## 主机概览

| 主机 | 定位 | 核心形态 | `stateVersion` |
| --- | --- | --- | --- |
| **`cocoa`** | 物理机桌面工作站（多主机模块解耦） | 最新主线内核（`linuxPackages_latest`）、Plymouth、Limine（支持 Secure Boot）、LUKS2 + TPM2、Btrfs 无状态根 + `preservation` + `btrbk`、AMD + NVIDIA（`dgpu`/`hybrid` 可切、Dynamic Boost、VA-API 硬解）、TLP（含 PPD D-Bus 兼容）、Mandara Login → `mango`（MangoWM）+ Mandara Shell、Nushell + Atuin、Rootless Podman + KVM/VFIO、Steam + Gamescope + GameMode + MangoHud | `26.11` |

- **二进制缓存**（除官方源外）：`install.determinate.systems`（Determinate Nix）、`cache.numtide.com`（`llm-agents.nix`）、`uontabc.cachix.org`（`fcitx5-theme-rime-ice`、`fcitx5-rime-ice`）、`mandara.cachix.org`（[Mandara Shell](https://github.com/theHamdiz/mandara)）。
- **CI 策略**：`push`/`PR` 跑严格快速校验（`--no-update-lock-file`、`flake check --no-build`、`nixfmt`、`deadnix`、`statix`、`formatMount`、全主机 NixOS/Home Manager/Nixvim 零警告）；完整系统构建通过手动触发 `ci.yml` 执行；每周一 `update-flake.yml` 在验证（自动确保 `mandara` 命中 Cachix 缓存）后自动创建/更新 `chore/update-flake` PR（需在仓库 `Settings → Actions → General → Workflow permissions` 勾选 `Allow GitHub Actions to create and approve pull requests`）。

## 桌面与系统特性

- **Mandara Shell + MangoWM 桌面**（保留可选 Niri 模块）：顶栏/侧栏、Dock（支持原生点击/右键隐藏与最小化窗口）、通知中心、OSD、应用启动器、剪贴板历史、Polkit 认证代理、原生锁屏（`mandara-lock` PAM）、Mandara Login 登录界面、GPU 壁纸引擎与取色器，内置 `gpu-screen-recorder`（NVENC 硬编录屏）、`ffmpeg`、`restic`、`ddcutil`（外接屏 DDC/CI 亮度，亮度键自动区分内置 `eDP-*` 与外接屏）。默认横向滚动布局（`scroller`，`Mod+N` 随时切换平铺/单窗/网格等布局），支持 **真·明/暗实时切换**（`Mod+Shift+W` 同步 GTK3/4、Fcitx5 ClassicUI、Ghostty、VS Code 并跨重启持久化）、**全屏按需 VRR**（`vrr_only_fullscreen`）、敏感浮层防录屏遮罩（`shield_when_capture`）、Vim 导航键位（`Mod+H/J/K/L`，保留方向键）与原生最小化/暂存台（`Mod+M` / `Mod+Shift+M` / `Mod+Z`）。
- **内核、电源、网络与存储治理**：`linuxPackages_latest` 主线内核（可按主机覆盖）、Plymouth 图形启动、TLP + `services.tlp.pd`（兼容 Mandara/GameMode 电源档位）、NVIDIA `dgpu`/`hybrid` 切换 + Dynamic Boost + `nvidia-vaapi-driver`、`earlyoom` 保护桌面会话（优先回收编译器/浏览器/VM）、`nftables` + `systemd-resolved`（DoT）+ TCP BBR + `inotify` 限额提升、`journald`（500M/14d）与 `coredump` 零膨胀策略、`rollback-root` 清理缓存并保留最近 10 份 `old_roots`、`x-gvfs-hide` 隐藏 `/btrfs` 与持久化挂载、安全 `SysRq = 176`、以及按需启用的 **YubiKey U2F 触摸认证**（`my.security.yubikeyU2f`）、**Tailscale / 加固 OpenSSH**（`modules/services/remote.nix`）与 **Restic / btrbk 异地加密备份**（`modules/services/backup.nix`）。
- **应用、容器、虚拟化与游戏**：Zen Browser、VS Code（自动明/暗 Nord / Nord Light 主题 + `json-merge` 可写配置）、Nautilus（现代 GNOME FileChooser Portal）+ Sushi Quick Look、mpv（Vulkan `waylandvk` 硬解 + `uosc` + `thumbfast` + 中英字幕优先）、OBS Studio（含 `obs-pipewire-audio-capture` + `obs-vkcapture`）、Zathura、KeePassXC、`nm-connection-editor`（屏蔽冲突的 `nm-applet` 自启）、`pwvucontrol`、`qalculate-gtk`、`gnome-disk-utility`、`baobab`；Rootless Podman（`docker` CLI 兼容、独立非快照存储子卷）+ KVM/VFIO（含 SPICE USB 重定向）；Steam + `steam-hardware` + `extest` + Gamescope（`capSysNice`）+ GameMode（联动 `swayidle` 游戏防锁屏）+ 紧凑 Nord MangoHud（`Shift_R+F12` 开关）。
- **终端、Shell、Git、Neovim IDE 与 Agent**：
  - **终端与 Shell**：Ghostty（Nord / Nord Light 双主题 + 可选 Mandara 动态壁纸色、`IosevkaTerm Nerd Font Mono`、`auto` 标签栏、单实例秒开）、Nushell + 安全 `direnv` 钩子（过滤 `mkShell` 内部键防止覆盖 `$env.SHELL`，`silent = true`）+ `nix-your-shell` + Carapace + Starship（多语言 + direnv + `$jobs`/`$status`）+ Atuin + Zoxide + Nord Fzf（`Ctrl+T`/`Alt+C` 带 `bat`/`eza` 预览）、`MANPAGER="nvim +Man!"`，以及 Nord 主题化的 `bat`、`lazygit`（`lg` 含退出切目录与 `delta` 分页）、`tealdeer`（自动更新）、`btop`、`fastfetch` 与现代 Nix/CLI 工具集。
  - **Yazi**：`full-border` / `git`（Nord 状态色）/ `smart-enter` / `glow` / `mount` / `jump-to-char`（`F`，保留原生 `f` 过滤）/ `toggle-pane`（`T` 最大化预览）/ `chmod`（`c m`），内置 Nord `syntect_theme` 与 `resvg` SVG 预览。
  - **Git 与 SSH**：Git LFS、Delta（随主题极性）、`git dft`（Difftastic 语法级 diff）、全局忽略（`.direnv/`、`result*` 等）、`commit.verbose`/`rerere.autoupdate`/`rebase.updateRefs`/`transfer.fsckObjects`、加固 `ssh`（多路复用 + 保活 + `IdentitiesOnly`）与 `ssh-agent`（4 小时密钥超时 + `lxqt-openssh-askpass` 图形弹窗），完整支持内联公钥与路径模式 SSH 签名及 `my.git.extraAllowedSigners`。
  - **Nixvim 全功能 IDE**：`nixd`（NixOS + Home Manager + Nixvim 选项补全）、`rust_analyzer`（`clippy`）、`clangd`、`lua_ls`、`gopls`、`ts_ls`、`bashls`、`nushell`、`taplo`、`yamlls`、`jsonls`；`conform-nvim`（含 `jsonc`/`shfmt`/`taplo`）+ `nvim-lint`（`statix`/`deadnix`/`shellcheck`）；`snacks`（仪表盘/文件树/选择器/浮窗通知/缩进线/引用高亮/Lazygit/终端）、`mini`（`ai`/`icons`/`statusline`/`pairs`/`surround`）、`flash`、`diffview`、`render-markdown`、`persistence` 会话恢复与 `image.nvim`（Kitty 协议）。
  - **Antigravity Agent**：`agy-fast`（Nushell 兼容 `env` 钩子 + `agy-fast-mcp` CLI）、`mcp-nixos` / `context7` / `deepwiki` MCP（`~/.gemini/config/mcp_config.json` 采用 `my.writableConfig` `json-merge` 策略，兼容 `agy mcp add`）、全局规则 `GEMINI.md` 与 `nixos-config` / `mandara-niri` / `nix-review` Skills。

## 目录结构

```text
.
├── .github/workflows/          # ci.yml（严格校验/手动构建）、update-flake.yml（每周缓存感知自动 PR）、cache-packages.yml（Cachix 推送）
├── flake.nix                   # Flake 输入、vaultix、nixosConfigurations、packages、checks.{formatting,deadnix,statix}、apps、devShells
├── hosts/cocoa/                # default.nix、disko.nix、hardware.nix
├── modules/
│   ├── core/                   # default.nix、boot.nix、dev.nix、secrets.nix、theme.nix
│   ├── hardware/               # default.nix、amd.nix、nvidia.nix、tlp.nix、btrfs-persist.nix
│   ├── desktop/                # default.nix、fonts.nix、input-method.nix、mandara.nix、mango.nix、niri.nix、apps.nix、gaming.nix
│   ├── services/               # default.nix、virt.nix、containers.nix、remote.nix、backup.nix
│   └── home/
│       ├── *.nix               # default.nix、writable-config.nix、shell.nix、git.nix、yazi.nix、tools.nix、agent.nix
│       ├── agent/              # GEMINI.md、skills/{nixos-config,mandara-niri,nix-review}/SKILL.md
│       ├── neovim/             # default.nix、lsp.nix、ui.nix、dashboard-banner.nix、keymaps.nix
│       └── desktop/            # default.nix、mango.nix、niri.nix、mandara.nix、session.nix、terminal.nix、theme.nix、fcitx5.nix、apps.nix、vscode.nix
└── overlays/default.nix        # fcitx5-theme-rime-ice、fcitx5-rime-ice
```

## 常用命令

```sh
git add -N .                                             # 新增 .nix 文件先纳入 Git 跟踪
nix fmt                                                  # 格式化全部 .nix 文件
deadnix --fail && statix check                           # 静态检查死代码与 Nix 反模式
nix flake check --no-build --no-update-lock-file         # 校验 Flake 输出（不隐式改写 lock）
nix build --no-link --no-update-lock-file \
  .#checks.x86_64-linux.formatting \
  .#checks.x86_64-linux.deadnix \
  .#checks.x86_64-linux.statix                           # 运行全部静态检查

nh os test                                               # 临时激活测试（重启回退）
nh os switch                                             # 切换并设为默认启动项
nh os boot                                               # 仅写入下次启动项
nh clean all --keep 5 --no-direnv                        # 清理旧 generation（--no-direnv 保护 nix-direnv 缓存）
dix last                                                 # 对比最近两次系统 generation 包变化（或 dix diff / nvd diff）
nix-melt                                                 # TUI 浏览 flake.lock 依赖树
nix-inspect                                              # TUI 检查 Nix 配置与表达式
nix-diff <drvA> <drvB>                                   # 对比两个 Derivation 的构建差异
```

- **开发 Shell**：`nix develop`（别名 `dev`，由 `nix-your-shell` 自动保持在 Nushell 中；`direnv` 进入目录自动静默加载）
- **常用 Shell 别名**：`v`（`nvim`）、`l`/`ll`/`la`（`eza --icons=auto`）、`cat`（`bat --paging=never`）、`lg`（`lazygit` 退出切目录）、`y`（`yazi` 退出切目录）
- **项目模板**：直接使用官方模板 `nix flake init -t templates#<name>`（如 `templates#rust`）
- **临时运行**：`, <command>`（`nix-index-database` + `comma`）
- **数据备份**：`btrbk` 每小时快照 `@persist` 至 `/btrfs/@snapshots`（留存 `24h 7d`，自动跳过 `Downloads`/`Videos`/`Steam`/`Trash`/缓存/`containers` 子卷）；`@root` 每次启动重置为 `@root-blank`（归档至 `/btrfs/old_roots`，最多保留 10 份 / 14 天）

## Mandara Shell 使用说明

- **首次初始化 Niri 联动**：首次登录 Niri 后在终端运行一次 `mandara setup`（**不要加 `--autostart`**，因 `systemd.user.services.mandara` 已随 `graphical-session.target` 自动启动）。Niri 已通过 `include optional=true "~/.config/mandara/generated/niri.kdl"` 挂载 Mandara 生成的图层与边框规则。
- **可视化自定义**：按 **`Mod+,`**（或运行 `mandara studio`）打开 **Mandara Studio**，可实时调整顶栏布局、Looks 主题、壁纸与幻灯片、桌面小组件、插件权限（如需使用 `Mod+Shift+C` 取色器请在 Studio 中启用 `color-picker` 插件）、锁屏与登录界面。`programs.mandara.settings` 保持留空，所有修改直接保存在 `~/.config/mandara`（登录界面保存在 `/etc/mandara`）并已持久化。
- **壁纸与明/暗实时切换**：将壁纸放入 `~/Pictures/Wallpapers`，按 **`Mod+W`** 打开壁纸选择器，按 **`Mod+Shift+W`** 一键切换深色 / 浅色（`~/.config/gtk-{3,4}.0` 已持久化且移除静态暗色 `gtk.css` 覆盖，GTK、Fcitx5、Ghostty 与 VS Code 均自动同步并在重启后保留）。
- **锁屏、分策略空闲与游戏防打扰**：`Mod+Escape`（`loginctl lock-session`）及合盖/休眠前锁定由 Mandara 原生接管；声明式 `swayidle` 自动区分供电状态（**电池**：5 分钟锁屏 / 7 分钟熄屏 / 15 分钟休眠；**插电**：10 分钟锁屏 / 15 分钟熄屏、不强制休眠），并在 GameMode 活跃期间自动暂停锁屏与熄屏。
- **更新 Mandara**：因由 Nix Flake 管理，请勿使用 Studio 内置自更新。`mandara` 从源码编译需约 70 分钟及 31 GiB 内存/交换空间，建议通过 `update-flake.yml`（已内置 `mandara.cachix.org` 缓存命中回落）更新，或手动确认命中缓存后再 `nh os switch`。

> 自定义 Neovim 首页插画：放入 `~/Pictures/nvim-dashboard.{png,jpg,jpeg,webp,avif,svg}` 即可覆盖内置富士山 SVG。

## 系统部署

### `cocoa`（Live ISO 同盘双系统：Disko + LUKS2 + TPM2 + Secure Boot）

> [!WARNING]
> [hosts/cocoa/disko.nix](hosts/cocoa/disko.nix) 为**分区级 Disko**（`destroy = false`，仅操作 `NIXBOOT` 和 `NIXLUKS`），不会改动 Windows 分区；执行时务必用 `--mode format,mount`。若 Windows 开启了 BitLocker，启用 Secure Boot 前先暂停保护或备好 48 位恢复密钥。

#### 1. 准备空间、BIOS、显卡与联网

- **Windows**：磁盘管理压缩卷留出**未分配空间**（勿格式化）；有 BitLocker 先备份恢复密钥；若后续需与 NixOS 共享 NTFS 游戏盘，顺手在 Windows 关闭**快速启动**（管理员执行 `powercfg /h off`）。
- **BIOS**：开启 UEFI（关 CSM）、AMD-V/IOMMU、TPM 2.0/fTPM；**先关 Secure Boot**（第 9 步再开启）。
- **Live ISO 独显防黑屏（RTX 5060 等新卡）**：若 Live ISO 启动黑屏或卡在 `nouveau`，在引导菜单选中默认项按 **`e`**，在 `linux` 行末尾追加 `modprobe.blacklist=nouveau nouveau.modeset=0`（仍黑屏则追加 `nomodeset`，按 `Ctrl+X` 启动；也可先在 BIOS 临时切 Hybrid 核显装机，装完再切回独显直连）。**`nomodeset` 仅限 Live ISO 临时使用，切勿写入系统配置**。
- **Live ISO 联网、核对时间与可选 zram 扩容**（16 GiB 内存装机防 OOM）：

```sh
# 有线通常自动连通；Wi-Fi（Graphical ISO 用 nmcli/nmtui，Minimal ISO 用 wpa_supplicant + wpa_cli）：
nmcli device wifi list
nmcli device wifi connect "<SSID>" --ask

ping -c 2 github.com
timedatectl status

# 可选：动态新增 16G zram（用 hot_add 避开 ISO 默认占用的 zram0，防止 `no free zram device found`）
ID=$(cat /sys/class/zram-control/hot_add)
sudo zramctl "/dev/zram${ID}" --algorithm zstd --size 16G
sudo mkswap "/dev/zram${ID}" && sudo swapon --priority 100 "/dev/zram${ID}"
```

#### 2. 在未分配空间新建 `NIXBOOT` 与 `NIXLUKS`

> [!CAUTION]
> **`DISK` 必须是整块磁盘（如 `/dev/nvme0n1`），绝不能写成单个分区（如 `/dev/nvme0n1p3`）**，否则会在分区内套娃写入 GPT 表并导致 `partprobe` 报错。

`sgdisk -n 0:0:...` 仅从最大未分配空间分配，不会动已有分区：

```sh
lsblk -o NAME,SIZE,MODEL,PARTLABEL,FSTYPE,MOUNTPOINTS
DISK="/dev/nvme0n1"   # 替换为实际整块磁盘（不要带 p1/p2/p3！）

# 若此前已腾出单个空分区（如 nvme0n1p3），先核对确认非 Windows 分区后删回未分配空间：
# sudo wipefs -a /dev/nvme0n1p3 && sudo sgdisk -d 3 "$DISK" && sudo partprobe "$DISK"

sudo sgdisk -p "$DISK"
sudo sgdisk -n 0:0:+2G -t 0:ef00 -c 0:NIXBOOT "$DISK"
sudo sgdisk -n 0:0:0   -t 0:8309 -c 0:NIXLUKS "$DISK"
sudo partprobe "$DISK" || sudo partx -u "$DISK"
sudo udevadm settle

# 核对：仅新增这两个分区且 FSTYPE 为空
ls -l /dev/disk/by-partlabel/
lsblk -o NAME,SIZE,PARTLABEL,FSTYPE "$DISK"
```

> 若 `partprobe` 报分区被占用，先执行 `sudo umount -R /mnt 2>/dev/null; sudo swapoff -a`（及关闭旧 `cryptsetup` 映射）再重试；同分区重装时，先卸载并关闭 `cryptroot`，执行 `sudo wipefs -a /dev/disk/by-partlabel/NIXBOOT /dev/disk/by-partlabel/NIXLUKS` 后直跳第 3 步。

#### 3. 克隆仓库并执行分区级 Disko

过程中会要求输入两次 **LUKS2 强恢复密码**（刷 BIOS / TPM 重置时兜底）：

```sh
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c \
  git clone https://github.com/uontabc/nixos-config.git /tmp/nixos-config
cd /tmp/nixos-config

sudo nix --extra-experimental-features "nix-command flakes" run .#disko -- \
  --mode format,mount ./hosts/cocoa/disko.nix

# 核对（极其重要！）
sudo cryptsetup status cryptroot            # active，含 discards / no_read_workqueue / no_write_workqueue
findmnt -R /mnt                           # 必须同时包含 /mnt、/mnt/boot、/mnt/nix、/mnt/persist、/mnt/var/log
sudo btrfs subvolume list /mnt            # 必须包含 @root、@root-blank、@nix、@persist、@snapshots、@log
```

> [!IMPORTANT]
> 进入第 4–7 步前，**务必确认 `findmnt -R /mnt` 中 5 个挂载点全部就位**：漏挂 `/mnt/boot` 会在安装末尾报 `efibootmgr` 失败；漏挂 `/mnt/nix` 或 `/mnt/persist` 会把系统与密码误写入 `@root`，首次重启被 `rollback-root` 归档后会掉入 initrd 紧急模式（见下方救援手册）。

#### 4. 写入持久化用户密码

因启用无状态根且 `users.mutableUsers = false`，须提前写入密码哈希（注意关闭 `CapsLock`，屏幕不回显）：

```sh
sudo install -d -m 0700 /mnt/persist/secrets
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#mkpasswd -c \
  mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
sudo chmod 0600 /mnt/persist/secrets/password

# 核对：必须非空且输出 "$y$" 才说明哈希有效
sudo head -c 3 /mnt/persist/secrets/password; echo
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

因第 6 步已将目录归属改为 `1000:100`，`sudo nixos-install` 以 `root` 执行时使用 **`path:.#cocoa`** 可避免新版 Nix `libgit2` 报 `repository path ... is not owned by current user`（同时也自动纳入未 `git add` 的 `hardware.nix`）：

```sh
cd /mnt/persist/home/uontabc/nixos-config

# 可选：若担心 Live ISO 内存 /tmp 空间不足，将临时目录指到硬盘
sudo mkdir -p /mnt/tmp && export TMPDIR=/mnt/tmp

# 可选：若 main 的 mandara 旧锁文件未命中 Cachix，可先同步已验证的缓存锁文件：
# curl -fsSL https://raw.githubusercontent.com/uontabc/nixos-config/chore/update-flake/flake.lock -o flake.lock

sudo nixos-install --no-root-passwd --root /mnt --flake path:.#cocoa \
  --option extra-substituters "https://install.determinate.systems https://cache.numtide.com https://uontabc.cachix.org https://mandara.cachix.org" \
  --option extra-trusted-public-keys "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY= mandara.cachix.org-1:oOp26vScHzVwCDKAGScpvgPFE8r06UQpDyCdA5u1gh8="
```

#### 8. 重启并验证

```sh
cd / && sudo umount -R /mnt && sudo cryptsetup close cryptroot && sudo reboot
```

拔掉 U 盘，首次开机输入 LUKS2 恢复密码并在 **Mandara Login** 选择 Niri 登录，然后核对并完成用户态初始化：

```sh
findmnt / /boot /nix /persist /var/log /btrfs
ls -l /dev/tpmrm0
systemctl status btrbk-persist.timer libvirt-defaults tlp earlyoom
systemctl --user status mandara.service ssh-agent.service

# 首次用户态初始化清单：
mandara setup          # 同步 Niri drop-in（不要加 --autostart）
gh auth login          # GitHub CLI 与 Git 凭据助手
tldr --update          # 立即拉取首次 tealdeer 缓存（后续由定时器自动更新）
agy                    # 登录 Antigravity CLI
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
<summary>故障救援与回滚手册（Limine 回滚 / Btrfs 快照 / 装机常见坑快速修复）</summary>

- **Limine 启动项回滚**：本配置禁用 Limine 启动参数编辑器（`enableEditor = false`）；若新 generation 启动异常，开机在 Limine 菜单直接选择上一正常 generation 即可回退，进系统后执行 `nh os switch` 或 `git revert`。
- **从 Btrfs 快照恢复误删文件**：
  - 查看每小时持久化快照：`ls /btrfs/@snapshots`（按时间戳只读保存 `@persist` 历史，直接 `cp -a /btrfs/@snapshots/<ts>/home/uontabc/<path> ~/<path>` 恢复）。
  - 查看最近 10 次启动前的根分区归档：`ls /btrfs/old_roots`（排查遗漏持久化路径时可从中找回）。
- **安装末尾报 `efibootmgr ... -p /dev/mapper/cryptroot`**：说明 `/mnt/boot` 未挂载。先清空误写进未挂载目录的残留，再挂载 `NIXBOOT` 重跑安装（已缓存的包十几秒即可完成）：
  ```sh
  findmnt /mnt/boot || {
    sudo rm -rf /mnt/boot/*
    sudo mount -o umask=0077 /dev/disk/by-partlabel/NIXBOOT /mnt/boot
  }
  ```
- **首次开机输完 LUKS 密码后掉进 initrd `emergency mode`（`root account is locked`）**：
  进 Live ISO 解锁并挂载 Btrfs 顶层核对（`sudo cryptsetup open /dev/disk/by-partlabel/NIXLUKS cryptroot && sudo mkdir -p /tmp/btrfs && sudo mount -t btrfs -o subvol=/ /dev/mapper/cryptroot /tmp/btrfs && ls -la /tmp/btrfs`）：
  - **若缺 `@root-blank`**：补建空的只读快照即可启动：
    ```sh
    sudo btrfs subvolume create /tmp/btrfs/@root-empty
    sudo btrfs subvolume snapshot -r /tmp/btrfs/@root-empty /tmp/btrfs/@root-blank
    sudo btrfs subvolume delete /tmp/btrfs/@root-empty
    ```
  - **若 `@nix` 为空且 `old_roots/*` 里有 `nix` 与 `persist`**（装机时漏挂 `/mnt/nix`、`/mnt/persist` 导致误装进了 `@root`）：用 Btrfs 同盘 reflink 无需重装直接迁回（`/nix/store` 文件多，建元数据需 1–3 分钟，勿中断）：
    ```sh
    OLD=$(ls -d /tmp/btrfs/old_roots/* | head -n 1)
    sudo cp -a --reflink=auto "$OLD/nix/." /tmp/btrfs/@nix/
    sudo cp -a --reflink=auto "$OLD/persist/." /tmp/btrfs/@persist/
    ```
- **登录界面提示密码错误**：先按 `Ctrl+Alt+F3` 切 TTY 试登区分是 `greetd` 问题还是密码哈希问题；若 TTY 也报 `Login incorrect`，进 Live ISO 挂载 `@persist` 重写密码哈希并核对 `$y$` 前缀：
  ```sh
  sudo install -d -m 0700 /tmp/btrfs/@persist/secrets
  nix --extra-experimental-features "nix-command flakes" shell nixpkgs#mkpasswd -c \
    mkpasswd -m yescrypt | sudo tee /tmp/btrfs/@persist/secrets/password >/dev/null
  sudo chmod 0600 /tmp/btrfs/@persist/secrets/password
  sudo head -c 3 /tmp/btrfs/@persist/secrets/password; echo
  ```
- **Live ISO 救援挂载与 chroot 修复**：
  ```sh
  nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c \
    git clone https://github.com/uontabc/nixos-config.git /tmp/nixos-config
  sudo nix --extra-experimental-features "nix-command flakes" run /tmp/nixos-config#disko -- \
    --mode mount /tmp/nixos-config/hosts/cocoa/disko.nix

  sudo nixos-enter --root /mnt
  # chroot 内：cd /home/uontabc/nixos-config && nixos-rebuild boot --flake path:.#cocoa
  ```

</details>

<details>
<summary>按需扩展：Windows 引导与共享 Steam 库 / Vaultix / YubiKey U2F / Git SSH 签名 / 远程访问 / 异地备份 / 混合显卡</summary>

- **Limine 引导 Windows**：在 `hosts/cocoa/default.nix` 配置 `my.boot.extraEntries`（`PARTUUID` 用 `lsblk -o NAME,PARTUUID,PARTLABEL,FSTYPE` 查）：
  ```nix
  my.boot.extraEntries = ''
    /Windows
      protocol: efi
      path: guid(<WINDOWS_ESP_PARTUUID>):/EFI/Microsoft/Boot/bootmgfw.efi
  '';
  ```
  若 BitLocker 链式启动触发恢复密钥提示，改用 `protocol: efi_boot_entry` + `entry: Windows Boot Manager`（以 `efibootmgr` 为准）。
- **Windows 双系统时钟同步**：NixOS 硬件时钟使用 UTC，在 Windows 管理员终端执行 `reg add HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation /v RealTimeIsUniversal /t REG_DWORD /d 1 /f` 避免 8 小时偏移。
- **Windows NTFS 分区共享 Steam 游戏库**：
  1. 在 Windows 关闭快速启动（`powercfg /h off`），避免 NTFS 处于休眠锁状态。
  2. 在 `hosts/cocoa/default.nix` 用内核 `ntfs3` 声明式挂载（`UUID` 用 `lsblk -f` 查，`uid`/`gid` 用 `id` 核对）：
     ```nix
     fileSystems."/mnt/windows" = {
       device = "/dev/disk/by-uuid/<WINDOWS_NTFS_UUID>";
       fsType = "ntfs3";
       options = [ "rw" "uid=1000" "gid=100" "umask=0022" "nofail" "x-systemd.automount" "x-systemd.idle-timeout=600" ];
     };
     ```
  3. **将 `compatdata` 软链回 Linux Btrfs 盘**（NTFS 不支持 Wine 前缀里的冒号文件名），并在 Steam 添加该库后对共享游戏强制启用 Proton：
     ```sh
     mkdir -p ~/.local/share/Steam/steamapps/compatdata
     rm -rf /mnt/windows/SteamLibrary/steamapps/compatdata
     ln -s ~/.local/share/Steam/steamapps/compatdata /mnt/windows/SteamLibrary/steamapps/compatdata
     ```
- **Vaultix**：在 `flake.nix` 设置 `flake.vaultix.identity` → 主机导入 `inputs.vaultix.nixosModules.default` 并配 `vaultix.settings.hostPubkey` → 用 `nix run .#vaultix.app.x86_64-linux.{edit,renc}` 维护密文；声明 `vaultix.secrets."user-password"` 与 `vaultix.beforeUserborn = [ "user-password" ]` 可接管用户密码。
- **YubiKey U2F 触摸认证**：先执行 `mkdir -p ~/.config/Yubico && pamu2fcfg > ~/.config/Yubico/u2f_keys`（已持久化），再在主机开启 `my.security.yubikeyU2f.enable = true`（`sufficient` 模式，支持 `sudo`/`polkit-1`/`login`/`mandara-lock`，拔掉密钥仍可密码兜底）。
- **Git SSH 签名**：设置 `my.user.sshSigningKey`（支持内联公钥与 `~/.ssh/*.pub` 路径，均自动同步 `~/.config/git/allowed_signers`），可选追加 Home Manager 选项 `my.git.extraAllowedSigners`（如 GitHub noreply 邮箱）。
- **远程访问（`modules/services/remote.nix`）**：主机按需开启 `my.services.tailscale.enable = true` 与/或 `my.services.ssh.enable = true`（仅密钥登录、禁用密码与 root 登录）。
- **异地加密备份（`modules/services/backup.nix`）**：主机按需配置 `my.services.backup.restic`（定期加密备份 `/persist` 至 S3/R2/B2/NAS）或 `my.services.backup.btrbkRemote`（`btrbk` SSH 增量同步）。
- **NVIDIA 混合显卡切换（`modules/hardware/nvidia.nix`）**：默认 `dgpu` 独显直连；切回 BIOS 混合模式时设 `my.hardware.nvidia.mode = "hybrid"` 并填入 `amdgpuBusId` / `nvidiaBusId`（启用 PRIME Offload 与 RTD3 省电）。

</details>

## 快捷键速查

<details>
<summary>Niri、Mandara、Ghostty、Yazi、Shell 与 Neovim IDE（Neovim 内按 <code>Space ?</code> 搜索全部键位）</summary>

### Niri 与 Mandara

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Mod+T` / `Mod+Return` | Ghostty 终端 | `Mod+H/J/K/L`（或方向键） | 切换列 / 窗口焦点 |
| `Mod+E` | Ghostty + Yazi | `Mod+Shift+H/J/K/L`（或方向键） | 移动列 / 窗口 |
| `Mod+D` / `Mod+V` | Mandara 启动器 / 剪贴板 | `Mod+Ctrl+H/L`（或左右键，加 `Shift` 移列） | 切换显示器 |
| `Mod+W` / `Mod+Shift+W` | 壁纸选择器 / 明暗切换 | `Mod+Page_Up/Down`（加 `Shift` 移列）/ `Mod+滚轮` | 切换工作区 |
| `Mod+Shift+S` / `Mod+Shift+R` | Mandara 截图（标注/OCR）/ NVENC 录屏 | `Mod+1..9` / `Mod+Shift+1..9` | 切换 / 移列到工作区 1–9 |
| `Mod+Shift+C` / `Mod+Shift+N` | 取色器 / 护眼夜览开关 | `Mod+R` / `Mod+C` / `Mod+G` | 预设列宽（50/70/85%）/ 居中 / 标签页列 |
| `Mod+,` | 打开 Mandara Studio | `Mod+-` / `Mod+=` | 列宽 ±10%（加 `Ctrl` 调高度） |
| `Mod+Escape` / `Mod+Q` | Mandara 锁屏 / 关闭窗口 | `Mod+[` / `Mod+]` | 合并或移出左 / 右窗口 |
| `Mod+F` / `Mod+Shift+F` | 全屏 / 最大化列 | `Print` / `Shift+` / `Ctrl+` | Niri 区域 / 全屏 / 窗口截图 |
| `Mod+O` / `Mod+Grave` | 工作区总览 | `Mod+Space` / `Mod+Shift+Space` | 平铺浮动焦点 / 切换浮动 |
| `Mod+Shift+E` / `Ctrl+Alt+Delete` | Mandara 电源会话菜单 / 紧急退出 Niri | `Mod+Tab` / `Mod+Shift+/` / `Shift_R+F12` | 上一窗口 / 快捷键浮层 / MangoHud 开关 |

### Ghostty

| 快捷键 | 功能 |
| --- | --- |
| `Ctrl+Shift+O` / `Ctrl+Shift+E` | 向右 / 向下新建分屏 |
| `Ctrl+Alt+H/J/K/L` 或 `Ctrl+Alt+方向键` | 切换分屏焦点（`Ctrl+Alt+Tab` 循环） |
| `Ctrl+Alt+Shift+方向键` | 调整当前分屏大小 |
| `Ctrl+Shift+Enter` | 缩放 / 还原当前分屏 |
| `Ctrl+Shift+T` / `Ctrl+Tab` | 新建标签页 / 切换标签页（加 `Shift` 上一页；多标签自动显示标签栏） |

### Yazi 与 Shell

| 快捷键 / 命令 | 功能 |
| --- | --- |
| `y` / `lg`（Nushell） | 启动 Yazi / Lazygit 并在退出时切换当前目录 |
| `l` / `f` / `F` / `T` / `c m` / `M`（Yazi 内） | `smart-enter` / 原生过滤 / `jump-to-char` / 最大化预览 / `chmod` / 挂载管理 |
| `Ctrl+R` / `↑`（Nushell） | Atuin 模糊历史搜索 / 当前目录优先历史 |
| `Ctrl+T` / `Alt+C`（Nushell） | Fzf 文件搜索（`bat` 预览）/ 目录跳转（`eza` 树预览） |
| `git dft` | Difftastic 语法级 diff（普通 `git diff` 使用 Delta 分栏高亮） |

### Neovim IDE 常用快捷键

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Space Space` / `Space /` | 查找文件 / 全局 grep | `s` / `S` | Flash 快速跳转 / Treesitter 选区 |
| `Space e` / `Space h` | 文件侧栏 / 启动首页 | `]]` / `[[` | 上/下一个同符号引用（`Snacks.words`） |
| `Space gG` / `Space gg` | 浮动 Lazygit / Git 状态 | `Space gD` / `gH` / `gx` | Diffview 对比 / 文件历史 / 关闭 |
| `Space ss` / `sl` / `sS` | 恢复当前会话 / 最近会话 / 选择会话 | `Space cf` / `Space uf` | 手动格式化 / 切换保存时自动格式化 |
| `Space fn` / `Space um` | 通知历史 / 切换 Markdown 渲染 | `Ctrl+/` / `Esc Esc` / `Ctrl+h/j/k/l` | 浮动终端 / 退出终端模式 / 跨终端切窗口 |

</details>

## 许可证

本仓库原创配置采用 **MIT + NO CLAUDE License (`MITNC-1.0` / `LicenseRef-MITNC-1.0`)**，完整条款见 [LICENSE](LICENSE)。上游 Flake 输入与第三方软件包遵循各自原有协议。
