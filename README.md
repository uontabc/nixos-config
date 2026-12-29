# nixos-config

![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Determinate%20Nix-5277C3)
![Shell](https://img.shields.io/badge/Shell-Mandara%20%2B%20Niri-88c0d0)
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

自用的 NixOS Flake 桌面配置（主机 `cocoa`，`stateVersion = "26.11"`），用 `flake-parts`、Determinate Nix 和 Home Manager 组织。

## 配置概览

| 项目 | 说明 |
| --- | --- |
| 系统与引导 | `nixos-unstable`、`linuxPackages_latest`、Limine（Secure Boot）、Plymouth |
| 存储与持久化 | Disko 分区级双系统、LUKS2 + TPM2、Btrfs 无状态根（`preservation` + `btrbk`） |
| 硬件与电源 | AMD + NVIDIA（`dgpu`/`hybrid` 可切、Dynamic Boost）、TLP + `tlp-pd`、`earlyoom` + zram |
| 桌面环境 | Niri + [Mandara Shell](https://github.com/theHamdiz/mandara)（含 Mandara Login、锁屏、启动器、剪贴板、多屏管理、录屏） |
| 主题与字体 | Nord（`Mod+Shift+W` 切明暗，同步 GTK / Fcitx5 / Ghostty / VS Code）、`IosevkaTerm Nerd Font` + `Source Han Mono SC` |
| 输入法 | Fcitx5 + 雾凇拼音（`rime-ice`）、`fcitx5-mellow-themes` |
| 终端与 Shell | Ghostty、Nushell、Starship、Atuin、Zoxide、Carapace、Fzf、Yazi、Lazygit + Delta / Difftastic |
| 编辑器 | Nixvim（`nixd` / `rust_analyzer` / `clangd` 等，离开插入或搜索模式自动切英文输入法）、VS Code |
| 日常与游戏 | Zen Browser、Nautilus + Sushi、mpv、OBS、Zathura、KeePassXC、LocalSend、Telegram；Steam / Gamescope / GameMode / MangoHud |
| 容器与虚拟化 | Rootless Podman、KVM/VFIO |
| 二进制缓存 | 官方源、`install.determinate.systems`、`cache.numtide.com`、`uontabc.cachix.org`、`mandara.cachix.org` |

## 目录结构

```text
.
├── flake.nix             # inputs、nixosConfigurations、vaultix、packages、checks、apps、devShells
├── hosts/cocoa/          # 主机入口、分区级 disko.nix、hardware.nix
├── modules/
│   ├── core/             # 基础系统、引导、CLI 开发工具、Vaultix/U2F、Nord 配色与字体 token
│   ├── hardware/         # AMD、NVIDIA、TLP、Btrfs 回滚与持久化
│   ├── desktop/          # 字体、Fcitx5、Mandara、Niri、GUI 应用、游戏
│   ├── services/         # 虚拟化、容器、Tailscale/SSH、Restic/btrbk 备份
│   └── home/             # Shell、Git、Yazi、CLI 工具、Agent、Nixvim、桌面用户态配置
└── overlays/default.nix  # fcitx5-rime-ice
```

## 常用命令

```sh
git add -N .                                             # 新建 .nix 文件先纳入跟踪
nix fmt                                                  # 格式化
deadnix --fail && statix check                           # 静态检查
nix flake check --no-build --no-update-lock-file         # 校验 Flake 输出
nix build --no-link --no-update-lock-file \
  .#checks.x86_64-linux.formatting \
  .#checks.x86_64-linux.deadnix \
  .#checks.x86_64-linux.statix

nh os test                                               # 临时激活（重启回退）
nh os switch                                             # 切换并写入默认启动项
nh os boot                                               # 仅写入下次启动项
nh clean all --keep 5 --no-direnv                        # 清理旧 generation
dix last                                                 # 查看最近一次切换的包变化
```

- 开发环境：`nix develop`（别名 `dev`），`direnv` 进目录自动加载；临时跑单个命令可用 `, <cmd>`。
- 常用别名：`v`（`nvim`）、`l`/`ll`/`la`（`eza`）、`cat`（`bat`）、`lg`（`lazygit`）、`y`（`yazi`）。
- Neovim 首页插画：放图片到 `~/Pictures/nvim-dashboard.{png,jpg,jpeg,webp,avif,svg}` 可替换默认图。
- 快照与回滚：`btrbk` 每小时给 `@persist` 打快照到 `/btrfs/@snapshots`（保留 `24h 7d`，`Downloads`/`Videos`/`Steam`/`Trash`/缓存/`containers` 为独立子卷不进快照）；`@root` 每次重启重置为 `@root-blank`，旧根归档在 `/btrfs/old_roots`（保留最近 10 份 / 14 天）。

## Mandara 使用备忘

- **首次进 Niri**：在终端跑一次 `mandara setup` 同步 drop-in。不要加 `--autostart`，服务已经交给 `systemd.user` 启动。
- **界面与屏幕设置**：按 `Mod+,` 打开 Mandara Studio，顶栏、壁纸、多屏排布与热插拔配置档（`Displays`）都在这里改。`programs.mandara.settings` 刻意留空，修改直接保存在 `~/.config/mandara`（登录界面在 `/etc/mandara`）。
- **壁纸与明暗切换**：壁纸放到 `~/Pictures/Wallpapers`，`Mod+W` 选壁纸，`Mod+Shift+W` 切深浅色。
- **锁屏与休眠**：`Mod+Escape` 及合盖锁屏由 Mandara 处理；空闲策略由 `swayidle` 区分电池（5m 锁屏 / 7m 熄屏 / 15m 休眠）和插电（10m 锁屏 / 15m 熄屏），GameMode 活跃时自动暂停。
- **更新**：用 `nix flake update mandara && nh os switch`，不要点 Studio 里的自更新。`flake.nix` 已固定跟踪上游 `nix-cached` 分支，只会在 `mandara.cachix.org` 编好二进制缓存后推进版本。

## 部署与参考

<details>
<summary>安装步骤（<code>cocoa</code> 同盘双系统：Disko + LUKS2 + TPM2 + Secure Boot）</summary>

> [hosts/cocoa/disko.nix](hosts/cocoa/disko.nix) 是分区级配置（`destroy = false`），只动 `NIXBOOT` 和 `NIXLUKS`，不会碰 Windows 分区。执行时务必用 `--mode format,mount`；如果 Windows 开了 BitLocker，开 Secure Boot 前先暂停保护或备好恢复密钥。

### 1. 装前准备

- **Windows**：磁盘管理压缩卷留出未分配空间（不要格式化）；如果需要共享 NTFS 游戏盘，管理员跑一次 `powercfg /h off` 关掉快速启动。
- **BIOS**：开 UEFI（关 CSM）、AMD-V/IOMMU、TPM 2.0/fTPM；**先关 Secure Boot**，装完第 9 步再开。
- **Live ISO 独显黑屏**：RTX 5060 等新卡若卡在 `nouveau`，在引导项按 `e`，在 `linux` 行尾加 `modprobe.blacklist=nouveau nouveau.modeset=0`（还不行再加 `nomodeset`）。这些参数只用于 Live ISO，不要写进系统配置。
- **联网与临时 zram**（16 GiB 内存装机防 OOM）：

```sh
# Wi-Fi（Graphical ISO 用 nmcli/nmtui，Minimal ISO 用 wpa_supplicant）
nmcli device wifi list
nmcli device wifi connect "<SSID>" --ask

ping -c 2 github.com
timedatectl status

# 可选：额外挂一块 16G zram（用 hot_add 避开 ISO 默认的 zram0）
ID=$(cat /sys/class/zram-control/hot_add)
sudo zramctl "/dev/zram${ID}" --algorithm zstd --size 16G
sudo mkswap "/dev/zram${ID}" && sudo swapon --priority 100 "/dev/zram${ID}"
```

### 2. 划分 `NIXBOOT` 与 `NIXLUKS`

`DISK` 填整块盘（如 `/dev/nvme0n1`），不要填成单个分区（如 `nvme0n1p3`）。`sgdisk -n 0:0:...` 只从最大未分配空间划区：

```sh
lsblk -o NAME,SIZE,MODEL,PARTLABEL,FSTYPE,MOUNTPOINTS
DISK="/dev/nvme0n1"

# 如果之前已经划成了单个空分区，核对非 Windows 分区后删回未分配空间：
# sudo wipefs -a /dev/nvme0n1p3 && sudo sgdisk -d 3 "$DISK" && sudo partprobe "$DISK"

sudo sgdisk -p "$DISK"
sudo sgdisk -n 0:0:+2G -t 0:ef00 -c 0:NIXBOOT "$DISK"
sudo sgdisk -n 0:0:0   -t 0:8309 -c 0:NIXLUKS "$DISK"
sudo partprobe "$DISK" || sudo partx -u "$DISK"
sudo udevadm settle

ls -l /dev/disk/by-partlabel/
lsblk -o NAME,SIZE,PARTLABEL,FSTYPE "$DISK"
```

如果 `partprobe` 提示分区被占用，先 `sudo umount -R /mnt 2>/dev/null; sudo swapoff -a` 并关掉旧 `cryptsetup` 映射。同分区重装时，卸载并关闭 `cryptroot` 后执行 `sudo wipefs -a /dev/disk/by-partlabel/NIXBOOT /dev/disk/by-partlabel/NIXLUKS`，然后直接跳第 3 步。

### 3. 克隆仓库并跑 Disko

过程中输入两次 LUKS2 恢复密码（刷 BIOS 或 TPM 重置时兜底用）：

```sh
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c \
  git clone https://github.com/uontabc/nixos-config.git /tmp/nixos-config
cd /tmp/nixos-config

sudo nix --extra-experimental-features "nix-command flakes" run .#disko -- \
  --mode format,mount ./hosts/cocoa/disko.nix

# 核对挂载与子卷（5 个挂载点必须都在，否则后面会装错位置）
sudo cryptsetup status cryptroot
findmnt -R /mnt                           # /mnt、/mnt/boot、/mnt/nix、/mnt/persist、/mnt/var/log
sudo btrfs subvolume list /mnt            # @root、@root-blank、@nix、@persist、@snapshots、@log
```

### 4. 写入用户密码哈希

无状态根搭配 `users.mutableUsers = false`，需要先把密码哈希写进 `/persist`：

```sh
sudo install -d -m 0700 /mnt/persist/secrets
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#mkpasswd -c \
  mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
sudo chmod 0600 /mnt/persist/secrets/password

# 确认输出以 "$y$" 开头
sudo head -c 3 /mnt/persist/secrets/password; echo
```

### 5. 生成 `hardware.nix`

挂载与 LUKS 已在 `disko.nix` 里定义，加 `--no-filesystems`：

```sh
sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/cocoa/hardware.nix
cat ./hosts/cocoa/hardware.nix
```

确认里面没有 `fileSystems` 和 `boot.initrd.luks.devices`。

### 6. 复制配置到持久化目录

```sh
sudo install -d -m 0755 /mnt/persist/home/uontabc
sudo cp -a /tmp/nixos-config /mnt/persist/home/uontabc/nixos-config
sudo chown -R 1000:100 /mnt/persist/home/uontabc
```

### 7. 执行安装

用 `path:.#cocoa` 可以避开 root 访问 `1000:100` 仓库的 libgit2 属主报错，同时把刚生成的 `hardware.nix` 直接算进去：

```sh
cd /mnt/persist/home/uontabc/nixos-config

# 担心 Live ISO 内存 /tmp 不够可以改指到硬盘
sudo mkdir -p /mnt/tmp && export TMPDIR=/mnt/tmp

sudo nixos-install --no-root-passwd --root /mnt --flake path:.#cocoa \
  --option extra-substituters "https://install.determinate.systems https://cache.numtide.com https://uontabc.cachix.org https://mandara.cachix.org" \
  --option extra-trusted-public-keys "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY= mandara.cachix.org-1:oOp26vScHzVwCDKAGScpvgPFE8r06UQpDyCdA5u1gh8="
```

### 8. 重启与首次初始化

```sh
cd / && sudo umount -R /mnt && sudo cryptsetup close cryptroot && sudo reboot
```

拔掉 U 盘，输 LUKS 密码进 Mandara Login 选 Niri 登录后检查一下挂载和服务：

```sh
findmnt / /boot /nix /persist /var/log /btrfs
ls -l /dev/tpmrm0
systemctl status btrbk-persist.timer libvirt-defaults tlp earlyoom
systemctl --user status mandara.service ssh-agent.service

# 首次初始化
mandara setup          # 同步 Niri drop-in（不要加 --autostart）
gh auth login          # GitHub CLI 与 Git 凭据
tldr --update          # 拉取首份 tealdeer 缓存
agy                    # 登录 Antigravity CLI
```

然后在 `Mod+,` → **Displays** 里调好 `DP-1` / `eDP-1` 分辨率、缩放、VRR 并保存热插拔配置档。

### 9. 开启 Secure Boot 与绑定 TPM2

先开 Secure Boot 再绑 TPM2（导入密钥和开 Secure Boot 都会改变 PCR 7）：

1. **Secure Boot（`sbctl` + Limine）**
   - 有 BitLocker 先暂停保护；跑 `sudo sbctl create-keys`（持久化在 `/var/lib/sbctl`）。
   - BIOS 里把 Secure Boot 设为 **Setup Mode**，回系统跑 `sudo sbctl enroll-keys --microsoft`（需要主板 Option ROM 证书时追加 `--firmware-builtin`）。
   - 确认 `hosts/cocoa/default.nix` 中 `my.boot.secureBoot.enable = true`，执行 `nh os switch` 并用 `sudo sbctl verify /boot/efi/limine/BOOTX64.EFI` 核对签名。
   - 回 BIOS 开启 Secure Boot，开机用 `sudo sbctl status` 确认（Windows 进一次系统即可恢复 BitLocker）。

2. **TPM2 解锁 LUKS2**
   ```sh
   # 无 PIN 自动解锁（想加短 PIN 补上 --tpm2-with-pin=yes）
   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/NIXLUKS

   # 建议再生成一个恢复密钥离线保存
   sudo systemd-cryptenroll --recovery-key /dev/disk/by-partlabel/NIXLUKS
   sudo cryptsetup luksDump /dev/disk/by-partlabel/NIXLUKS
   ```
   刷完 BIOS 若 PCR 7 变化，先用恢复密码进系统再重绑：
   ```sh
   sudo systemd-cryptenroll --wipe-slot=tpm2 /dev/disk/by-partlabel/NIXLUKS
   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/NIXLUKS
   ```

</details>

<details>
<summary>故障恢复备忘（回滚 / 快照 / 常见装机报错）</summary>

- **Limine 回滚**：启动参数编辑器默认关闭（`enableEditor = false`）；新 generation 异常时直接在菜单选上一个正常项进系统，再 `nh os switch` 或 `git revert`。
- **从快照找回文件**：
  - `@persist` 每小时快照在 `/btrfs/@snapshots`，直接 `cp -a /btrfs/@snapshots/<ts>/home/uontabc/<path> ~/<path>`。
  - 最近 10 次启动前的根分区归档在 `/btrfs/old_roots`，漏配持久化时可以从这里翻。
- **安装末尾报 `efibootmgr ... -p /dev/mapper/cryptroot`**：说明 `/mnt/boot` 没挂上。清掉误写进去的文件再挂载重跑安装即可：
  ```sh
  findmnt /mnt/boot || {
    sudo rm -rf /mnt/boot/*
    sudo mount -o umask=0077 /dev/disk/by-partlabel/NIXBOOT /mnt/boot
  }
  ```
- **输完 LUKS 密码掉进 initrd `emergency mode`**：进 Live ISO 挂载 Btrfs 顶层检查（`sudo cryptsetup open /dev/disk/by-partlabel/NIXLUKS cryptroot && sudo mkdir -p /tmp/btrfs && sudo mount -t btrfs -o subvol=/ /dev/mapper/cryptroot /tmp/btrfs && ls -la /tmp/btrfs`）：
  - **缺 `@root-blank`**：补建空只读快照：
    ```sh
    sudo btrfs subvolume create /tmp/btrfs/@root-empty
    sudo btrfs subvolume snapshot -r /tmp/btrfs/@root-empty /tmp/btrfs/@root-blank
    sudo btrfs subvolume delete /tmp/btrfs/@root-empty
    ```
  - **`@nix` 为空但 `old_roots/*` 里有 `nix` 和 `persist`**（装机漏挂 `/mnt/nix`、`/mnt/persist`）：同盘 reflink 迁回即可（文件多，等 1–3 分钟别中断）：
    ```sh
    OLD=$(ls -d /tmp/btrfs/old_roots/* | head -n 1)
    sudo cp -a --reflink=auto "$OLD/nix/." /tmp/btrfs/@nix/
    sudo cp -a --reflink=auto "$OLD/persist/." /tmp/btrfs/@persist/
    ```
- **登录提示密码错误**：按 `Ctrl+Alt+F3` 切 TTY 测试；若 TTY 也报 `Login incorrect`，进 Live ISO 挂载 `@persist` 重写密码哈希并确认 `$y$` 前缀：
  ```sh
  sudo install -d -m 0700 /tmp/btrfs/@persist/secrets
  nix --extra-experimental-features "nix-command flakes" shell nixpkgs#mkpasswd -c \
    mkpasswd -m yescrypt | sudo tee /tmp/btrfs/@persist/secrets/password >/dev/null
  sudo chmod 0600 /tmp/btrfs/@persist/secrets/password
  sudo head -c 3 /tmp/btrfs/@persist/secrets/password; echo
  ```
- **Live ISO chroot 修复**：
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
<summary>可选模块与双系统配置（Windows 引导 / NTFS Steam 库 / Vaultix / U2F / 远程与备份 / 混合显卡）</summary>

- **Limine 引导 Windows**：在 `hosts/cocoa/default.nix` 加 `my.boot.extraEntries`（`PARTUUID` 用 `lsblk -o NAME,PARTUUID,PARTLABEL,FSTYPE` 查）：
  ```nix
  my.boot.extraEntries = ''
    /Windows
      protocol: efi
      path: guid(<WINDOWS_ESP_PARTUUID>):/EFI/Microsoft/Boot/bootmgfw.efi
  '';
  ```
  如果 BitLocker 链式启动弹恢复密钥，改用 `protocol: efi_boot_entry` + `entry: Windows Boot Manager`（以 `efibootmgr` 输出为准）。
- **Windows 时钟同步**：NixOS 硬件时钟用 UTC，在 Windows 管理员终端执行 `reg add HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation /v RealTimeIsUniversal /t REG_DWORD /d 1 /f`。
- **共享 Windows NTFS Steam 库**：
  1. Windows 关快速启动（`powercfg /h off`）。
  2. 在 `hosts/cocoa/default.nix` 用 `ntfs3` 挂载（`UUID` 用 `lsblk -f` 查）：
     ```nix
     fileSystems."/mnt/windows" = {
       device = "/dev/disk/by-uuid/<WINDOWS_NTFS_UUID>";
       fsType = "ntfs3";
       options = [ "rw" "uid=1000" "gid=100" "umask=0022" "nofail" "x-systemd.automount" "x-systemd.idle-timeout=600" ];
     };
     ```
  3. NTFS 不支持 Wine 前缀里的冒号文件名，把 `compatdata` 软链回 Linux 盘并在 Steam 对共享游戏强制启用 Proton：
     ```sh
     mkdir -p ~/.local/share/Steam/steamapps/compatdata
     rm -rf /mnt/windows/SteamLibrary/steamapps/compatdata
     ln -s ~/.local/share/Steam/steamapps/compatdata /mnt/windows/SteamLibrary/steamapps/compatdata
     ```
- **Vaultix**：在 `flake.nix` 填 `flake.vaultix.identity`，主机导入 `inputs.vaultix.nixosModules.default` 并配 `vaultix.settings.hostPubkey`，用 `nix run .#vaultix.app.x86_64-linux.{edit,renc}` 编辑密文；声明 `vaultix.secrets."user-password"` 与 `vaultix.beforeUserborn = [ "user-password" ]` 可接管用户密码。
- **YubiKey U2F**：先 `mkdir -p ~/.config/Yubico && pamu2fcfg > ~/.config/Yubico/u2f_keys`，再开 `my.security.yubikeyU2f.enable = true`（`sufficient` 模式，拔掉仍可用密码）。
- **Git SSH 签名**：设 `my.user.sshSigningKey`（支持内联公钥或 `~/.ssh/*.pub` 路径），附加校验公钥可填 `my.git.extraAllowedSigners`。
- **远程访问**：按需开 `my.services.tailscale.enable` 和 `my.services.ssh.enable`（`modules/services/remote.nix`）。
- **异地备份**：按需配 `my.services.backup.restic` 或 `my.services.backup.btrbkRemote`（`modules/services/backup.nix`）。
- **NVIDIA 混合显卡**：默认 `dgpu` 独显直连；切 BIOS 混合模式时设 `my.hardware.nvidia.mode = "hybrid"` 并填 `amdgpuBusId` / `nvidiaBusId`（`modules/hardware/nvidia.nix`）。

</details>

<details>
<summary>常用快捷键（Niri / Mandara / Ghostty / Yazi / Shell / Neovim）</summary>

### Niri 与 Mandara

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Mod+T` / `Mod+Return` | Ghostty | `Mod+H/J/K/L`（或方向键） | 切列 / 窗口焦点 |
| `Mod+E` | Ghostty + Yazi | `Mod+Shift+H/J/K/L`（或方向键） | 移动列 / 窗口 |
| `Mod+D` / `Mod+V` | 启动器 / 剪贴板 | `Mod+Ctrl+H/L`（加 `Shift` 移列） | 切显示器 |
| `Mod+W` / `Mod+Shift+W` | 壁纸 / 明暗切换 | `Mod+Page_Up/Down`（加 `Shift` 移列）/ `Mod+滚轮` | 切工作区 |
| `Mod+Shift+S` / `Mod+Shift+R` | 截图 / 录屏 | `Mod+1..9` / `Mod+Shift+1..9` | 切 / 移列到工作区 1–9 |
| `Mod+Shift+C` / `Mod+Shift+N` | 取色器 / 夜览开关 | `Mod+R` / `Mod+C` / `Mod+G` | 预设列宽（50/70/85%）/ 居中 / 标签列 |
| `Mod+,` | Mandara Studio | `Mod+-` / `Mod+=` | 列宽 ±10%（加 `Ctrl` 调高） |
| `Mod+Escape` / `Mod+Q` | 锁屏 / 关窗口 | `Mod+[` / `Mod+]` | 合并或移出左 / 右窗口 |
| `Mod+F` / `Mod+Shift+F` | 全屏 / 最大化列 | `Print` / `Shift+` / `Ctrl+` | Niri 区域 / 全屏 / 窗口截图 |
| `Mod+O` / `Mod+Grave` | 总览 | `Mod+Space` / `Mod+Shift+Space` | 平铺浮动切焦点 / 切浮动 |
| `Mod+Shift+E` / `Ctrl+Alt+Delete` | 电源菜单 / 退出 Niri | `Mod+Tab` / `Mod+Shift+/` / `Shift_R+F12` | 上一窗口 / 快捷键浮层 / MangoHud |

### Ghostty

| 快捷键 | 功能 |
| --- | --- |
| `Ctrl+Shift+O` / `Ctrl+Shift+E` | 向右 / 向下分屏 |
| `Ctrl+Alt+H/J/K/L` 或方向键 | 切分屏焦点（`Ctrl+Alt+Tab` 循环） |
| `Ctrl+Alt+Shift+方向键` | 调分屏大小 |
| `Ctrl+Shift+Enter` | 缩放 / 还原分屏 |
| `Ctrl+Shift+T` / `Ctrl+Tab` | 新标签页 / 切标签页（加 `Shift` 上一页） |

### Yazi 与 Shell

| 快捷键 / 命令 | 功能 |
| --- | --- |
| `y` / `lg` | 启动 Yazi / Lazygit，退出时同步工作目录 |
| `l` / `f` / `F` / `T` / `c m` / `M` | `smart-enter` / 过滤 / `jump-to-char` / 最大化预览 / `chmod` / 挂载 |
| `Ctrl+R` / `↑` | Atuin 全局历史 / 当前目录优先历史 |
| `Ctrl+T` / `Alt+C` | Fzf 搜文件 / 跳目录 |
| `git dft` | Difftastic diff（普通 `git diff` 用 Delta） |

### Neovim（按 `Space ?` 搜全部键位）

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Space Space` / `Space /` | 找文件 / 全局 grep | `s` / `S` | Flash 跳转 / Treesitter 选区 |
| `Space e` / `Space h` | 文件侧栏 / 首页 | `]]` / `[[` | 上/下一个同符号引用 |
| `Space gG` / `Space gg` | Lazygit / Git 状态 | `Space gD` / `gH` / `gx` | Diffview 对比 / 文件历史 / 关闭 |
| `Space ss` / `sl` / `sS` | 恢复当前 / 最近 / 选择会话 | `Space cf` / `Space uf` | 手动格式化 / 开关保存格式化 |
| `Space fn` / `Space um` | 通知历史 / 切 Markdown 渲染 | `Ctrl+/` / `Esc Esc` / `Ctrl+h/j/k/l` | 浮动终端 / 退终端模式 / 跨终端切窗 |

</details>

## 许可证

本仓库原创配置采用 **MIT + NO CLAUDE License (`MITNC-1.0` / `LicenseRef-MITNC-1.0`)**，见 [LICENSE](LICENSE)；第三方软件包遵循各自原有协议。
