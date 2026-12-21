# nixos-config

[![CI](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml)
[![Update Flake Lock](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml)
![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Determinate%20Nix-5277C3)
![Theme](https://img.shields.io/badge/Theme-GitHub%20Light-0969da)
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

基于 Flake、`flake-parts`、Determinate Nix 与 Home Manager 的双主机 NixOS 配置，统一使用 **GitHub Light Default** 主题与模块化结构。

## 主机概览

| 主机 | 定位 | 核心形态 | `stateVersion` |
| --- | --- | --- | --- |
| **`studio`** | 物理机桌面工作站 | Limine（支持 Secure Boot）、LUKS2 + TPM2、Btrfs 无状态根 + `preservation` + `btrbk`、AMD + NVIDIA、`greetd` → `niri`、KVM/VFIO | `26.11` |
| **`core`** | Windows WSL 开发环境 | `nixos-wsl`、Windows GPU 桥接、WSLg 剪贴板、Nushell + Nixvim + Zellij 纯 CLI 工作流 | `26.05` |

二进制缓存除官方源外还启用了 `https://install.determinate.systems`（Determinate Nix）、`https://cache.numtide.com`（`llm-agents.nix`）与 `https://uontabc.cachix.org`（[bay-browser.nix](https://github.com/uontabc/bay-browser.nix)、`fcitx5-themes-candlelight`）。

## 目录结构

```text
.
├── .github/workflows/          # ci.yml（push/PR 快速校验，手动可触发双机构建）、update-flake.yml（每日更新与双机构建）、cache-packages.yml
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

### `studio`（Live ISO 同盘双系统安装：Disko + LUKS2 + TPM2 + Secure Boot）

> [!WARNING]
> [hosts/studio/disko.nix](hosts/studio/disko.nix) 采用**分区级 Disko**（`destroy = false`，仅操作 `NIXBOOT` 和 `NIXLUKS` 两个分区），不会改动同一块盘上的 Windows 分区；执行 Disko 时务必使用 `--mode format,mount`，切勿手动对 Windows 分区执行格式化。若 Windows 开启了 BitLocker，启用 Secure Boot 前请先暂停 BitLocker 保护或备份 48 位恢复密钥。

#### 1. Windows 腾出空间、BIOS 设置与 Live ISO 联网

- **Windows 侧**：在「磁盘管理」压缩卷腾出未分配空间（不要格式化，留作未分配即可）；如开启了 BitLocker，记好 48 位恢复密钥。
- **BIOS 设置**：启用 **UEFI**（关闭 CSM）、开启 **AMD-V / IOMMU**、开启 **TPM 2.0 / AMD fTPM**，并**先关闭 Secure Boot**（装完进入系统后再按第 9 步开启 Secure Boot 并绑定 TPM2）。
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

#### 2. 在未分配空间新建两个 NixOS 分区（不动 Windows）

先查看现有磁盘与分区，确认目标盘路径（如 `/dev/nvme0n1`）：

```sh
lsblk -o NAME,SIZE,MODEL,PARTLABEL,FSTYPE,MOUNTPOINTS
```

在未分配空闲空间里新建 **2G ESP（`NIXBOOT`）** 和 **剩余全部空间的 LUKS 分区（`NIXLUKS`）**——`sgdisk -n 0:0:...` 只会从最大未分配空闲块分配，不会改动已有 Windows 分区：

```sh
DISK="/dev/nvme0n1"   # 替换为你的实际磁盘路径

# 1) 先查看原分区表（核对 Windows 分区都在）
sudo sgdisk -p "$DISK"

# 2) 在未分配空间依次创建 NIXBOOT (2G, EF00) 和 NIXLUKS (剩余空间, 8309)
sudo sgdisk -n 0:0:+2G -t 0:ef00 -c 0:NIXBOOT "$DISK"
sudo sgdisk -n 0:0:0   -t 0:8309 -c 0:NIXLUKS "$DISK"
sudo partprobe "$DISK"
sudo udevadm settle

# 3) 核对结果：仅新增 NIXBOOT 和 NIXLUKS，Windows 分区完好且两新分区 FSTYPE 为空
ls -l /dev/disk/by-partlabel/
lsblk -o NAME,SIZE,PARTLABEL,FSTYPE "$DISK"
```

> [!NOTE]
> 日后若要在同一对 `NIXBOOT` / `NIXLUKS` 分区上重装 NixOS，先执行 `sudo wipefs -a /dev/disk/by-partlabel/NIXBOOT /dev/disk/by-partlabel/NIXLUKS` 清空旧签名（确保已卸载并关闭 `cryptroot`），即可直接跳到第 3 步。

#### 3. 克隆配置并运行分区级 Disko（LUKS2 + Btrfs + `@root-blank`）

Live ISO 默认未预装 `git`，用临时 shell 拉取仓库到 `/tmp/nixos-config`：

```sh
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c \
  git clone https://github.com/uontabc/nixos-config.git /tmp/nixos-config
cd /tmp/nixos-config
```

运行分区级 Disko（`--mode format,mount`，不带 `destroy`），期间会提示输入两次 **LUKS2 强恢复密码**（务必牢记，后续刷 BIOS 或重置 TPM 时靠它兜底），随后自动格式化 `NIXBOOT`（FAT32）、打开 `/dev/mapper/cryptroot`、格式化 Btrfs（`-L NIXROOT`）、创建子卷与 `@root-blank` 只读空快照并挂载到 `/mnt`：

```sh
sudo nix --extra-experimental-features "nix-command flakes" run .#disko -- \
  --mode format,mount ./hosts/studio/disko.nix
```

**务必核对加密卷、挂载与快照**（若缺少 `@root-blank`，重启时 initrd 的 `rollback-root` 会拒绝启动）：

```sh
sudo cryptsetup status cryptroot
findmnt -R /mnt
sudo btrfs subvolume list /mnt
```

预期结果：
- `cryptsetup status cryptroot` 显示 `active`，底层设备为 `NIXLUKS` 分区，标志含 `discards` / `no_read_workqueue` / `no_write_workqueue`。
- `findmnt -R /mnt` 包含 `/mnt`（`/dev/mapper/cryptroot[@root]`）、`/mnt/boot`（`NIXBOOT` FAT32）、`/mnt/nix`（`@nix`）、`/mnt/persist`（`@persist`）、`/mnt/var/log`（`@log`）。
- `btrfs subvolume list /mnt` 包含 `@root`、`@root-blank`、`@nix`、`@persist`、`@snapshots`、`@log`。

#### 4. 写入持久化用户密码

`studio` 启用了无状态根且设置 `users.mutableUsers = false`，用户 `uontabc` 的登录密码哈希必须提前写入 `/mnt/persist/secrets/password`（Minimal ISO 未预装 `mkpasswd`，通过临时 shell 运行）：

```sh
sudo install -d -m 0700 /mnt/persist/secrets
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#mkpasswd -c \
  mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
sudo chmod 0600 /mnt/persist/secrets/password
sudo ls -l /mnt/persist/secrets/password   # 确认权限为 0600 且非空
```

#### 5. 生成并检查 `hosts/studio/hardware.nix`

文件系统挂载和 `boot.initrd.luks.devices.cryptroot` 均由 `disko.nix` 统一声明，生成硬件配置时必须带 `--no-filesystems`：

```sh
sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/studio/hardware.nix
cat ./hosts/studio/hardware.nix
```

确认文件中**不包含** `fileSystems` 与 `boot.initrd.luks.devices`，且 `boot.initrd.availableKernelModules` 包含本机 NVMe/磁盘控制器驱动。

#### 6. 将配置复制到持久化目录

因为每次重启都会重置 `@root`（`/tmp` 不会保留），必须在安装前把包含本机 `hardware.nix` 的仓库放到 `preservation` 持久化的 `~/nixos-config`（对应 `/mnt/persist/home/uontabc/nixos-config`，`uontabc` 的 UID/GID 为 `1000:100`）：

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
  --option extra-substituters "https://install.determinate.systems https://cache.numtide.com https://uontabc.cachix.org" \
  --option extra-trusted-public-keys "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY="
```

#### 8. 卸载、关闭加密卷并重启验证

```sh
cd /
sudo umount -R /mnt
sudo cryptsetup close cryptroot
sudo reboot
```

拔掉安装 U 盘，重启进入 Limine 菜单（首次启动需手输第 3 步设置的 LUKS2 恢复密码，之后在 `tuigreet` 用 `uontabc` 和第 4 步设置的密码登录 Niri 桌面），进入后验证：

```sh
findmnt / /boot /nix /persist /var/log /btrfs
ls -l /dev/tpmrm0
systemctl status btrbk-persist.timer libvirt-defaults
cd ~/nixos-config && git status   # 按需提交本地 hardware.nix 改动
```

#### 9. 开启 Limine Secure Boot 并绑定 TPM2 解锁（严格按顺序）

> [!IMPORTANT]
> **必须先开启 Secure Boot 再绑定 TPM2**。导入自定义密钥并开启 Secure Boot 会改变 TPM PCR 7；若顺序相反，开启 Secure Boot 后 TPM2 会因 PCR 7 变化无法自动解锁。

1. **开启 Secure Boot（Limine + `sbctl`）**：
   - 如 Windows 开启了 BitLocker，先暂停 BitLocker 保护（或备好 48 位恢复密钥）。
   - 生成密钥（自动持久化在 `/var/lib/sbctl`）：
     ```sh
     sudo sbctl create-keys
     ```
   - 重启进 BIOS 将 Secure Boot 切换为 **Setup Mode**，回到 NixOS 后导入密钥（保留微软证书以兼容 Windows；若主板 Option ROM 需厂商证书可追加 `--firmware-builtin`）：
     ```sh
     sudo sbctl enroll-keys --microsoft
     ```
   - 编辑 `~/nixos-config/hosts/studio/default.nix`，将 `my.boot.secureBoot.enable` 改为 `true`，然后重建并核对 Limine EFI 签名（Limine 通过内置 BLAKE2b 哈希校验内核，因此只需验证 `BOOTX64.EFI` 本身）：
     ```sh
     nh os switch
     sudo sbctl verify /boot/efi/limine/BOOTX64.EFI
     ```
   - 重启进 BIOS 正式打开 **Secure Boot**，进系统后确认 `sudo sbctl status` 显示 Secure Boot 已启用（Windows 若此前暂停了 BitLocker，重启进一次 Windows 恢复保护即可适配新的 PCR 7）。

2. **绑定 TPM2 解锁 LUKS2**（确认 Secure Boot 已生效后再执行）：
   ```sh
   # 方式 A：无 PIN 自动解锁（适合桌面 / 追求省心）
   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/NIXLUKS

   # 方式 B：TPM2 + 短 PIN 双因素解锁（适合笔记本防盗）
   # sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 --tpm2-with-pin=yes /dev/disk/by-partlabel/NIXLUKS

   # 强烈建议：生成应急恢复密钥并离线妥善保存
   sudo systemd-cryptenroll --recovery-key /dev/disk/by-partlabel/NIXLUKS

   # 检查 LUKS2 密钥槽（确认密码槽 + TPM2 槽 + 恢复密钥槽）
   sudo cryptsetup luksDump /dev/disk/by-partlabel/NIXLUKS
   ```
   - 后续随时可在无 PIN / 带 PIN 间切换，或在刷 BIOS 导致 PCR 7 变化后重新绑定（先用恢复密码开机，再执行）：
     ```sh
     sudo systemd-cryptenroll --wipe-slot=tpm2 /dev/disk/by-partlabel/NIXLUKS
     sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/NIXLUKS
     ```

<details>
<summary>首次启动后按需配置：Limine 引导 Windows / Vaultix / Git SSH 签名</summary>

- **Limine 菜单引导 Windows**：
  - 用 `lsblk -o NAME,PARTUUID,PARTLABEL,FSTYPE` 找到 Windows ESP 分区的 `PARTUUID`，在 `hosts/studio/default.nix` 配置 `my.boot.extraEntries`：
    ```nix
    my.boot.extraEntries = ''
      /Windows
        protocol: efi
        path: guid(<WINDOWS_ESP_PARTUUID>):/EFI/Microsoft/Boot/bootmgfw.efi
    '';
    ```
  - 若 Windows 开启了 BitLocker 且链式启动触发恢复密钥提示，改用固件启动项协议（名称以 `efibootmgr` 输出为准）：
    ```nix
    my.boot.extraEntries = ''
      /Windows
        protocol: efi_boot_entry
        entry: Windows Boot Manager
    '';
    ```
- **Live ISO 救援挂载**：如需再次从 Live ISO 挂载现有加密系统（不清空数据），只需运行 `sudo nix --extra-experimental-features "nix-command flakes" run .#disko -- --mode mount ./hosts/studio/disko.nix`。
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
  --option extra-substituters "https://install.determinate.systems https://cache.numtide.com" \
  --option extra-trusted-public-keys "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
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
| `Mod+D` / `Mod+V` | Vicinae 启动器 / 剪贴板历史 | `Mod+Ctrl+Left` / `Right` | 切换显示器焦点 |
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

## 许可证

本仓库原创配置采用 **MIT + NO CLAUDE License (`MITNC-1.0` / `LicenseRef-MITNC-1.0`)**，完整条款见 [LICENSE](LICENSE)。上游 Flake 输入与第三方软件包继续遵循其各自原有协议。
