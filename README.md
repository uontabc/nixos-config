# nixos-config

[![CI](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml)
[![Update Flake Lock](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml)
![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Lix-7aa2f7)
![Theme](https://img.shields.io/badge/Theme-GitHub%20Light-0969da)

基于 Flake、`flake-parts`、Lix 与 Home Manager 的模块化双主机 NixOS 配置，覆盖桌面主机 `studio` 与 WSL 开发环境 `core`。

## 主机概览

| 主机 | 形态与底层 | 桌面 / 会话 | 主要组件 | `stateVersion` |
| --- | --- | --- | --- | --- |
| **`studio`** | 物理机（AMD Ryzen + NVIDIA 开源驱动）、`disko` + Btrfs 无状态根 + `preservation` + `btrbk`、`fwupd`、`pcscd`、按需 `lanzaboote` | `greetd`/`tuigreet` → `niri`、`ashell`、`fuzzel`、`cliphist`、`udiskie`、`swaylock`、`swayidle`、`kanshi` | Ghostty、Zen Browser、[Bay Browser](https://github.com/uontabc/bay-browser.nix)、VS Code、Nautilus、Loupe、mpv、Zathura、KeePassXC、LocalSend、Telegram、QQ、OBS、Steam + `dwproton-bin`、KVM/QEMU + libvirt + VFIO、`antigravity-cli`、`dsh` | `26.11` |
| **`core`** | Windows NixOS-WSL（GPU 桥接 + `nvidia-smi`、WSLg `wl-clipboard`） | Zsh + Zellij | Zsh、Starship、Yazi、Nixvim（`sixel` 看图）、`nix-index` + `comma`、`age` + YubiKey、CLI 开发工具链、`antigravity-cli` | `26.05` |

**共享特性**：统一 **GitHub Light Default** 主题（[theme.nix](modules/core/theme.nix)）、Lix + `nh` + `direnv`/`nix-direnv` + `nix-ld`、Nixvim + LSP/Treesitter/`blink.cmp`/`snacks`、`ssh-agent` + Git SSH/YubiKey 签名、`gh` 凭据助手；二进制缓存使用 `cache.numtide.com` 与 `uontabc.cachix.org`（`bay-browser`、`fcitx5-themes-candlelight`）。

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
git add -N .                     # 新增 .nix 文件后先纳入 Git 跟踪
nix fmt                          # 格式化全部 .nix 文件
nix flake check --no-build       # 校验 Flake 输出
nix build --no-link .#checks.x86_64-linux.formatting

nh os test                       # 临时激活测试（重启回退）
nh os switch                     # 切换并设为默认启动项
nh os boot                       # 仅写入下次启动项
nh clean all --keep 5            # 清理旧 generation
```

**开发 Shell 与模板**：`nix develop`（默认仓库环境，别名 `dev`）、`nix develop .#rust` / `.#cpp`、`nix flake init -t github:uontabc/nixos-config#rust`（或 `#cpp`）、`, <cmd>`（通过 `comma` 临时运行未安装命令）。

> [!TIP]
> 将图片放到 `~/Pictures/nvim-dashboard.{png,jpg,jpeg,webp,avif,svg}` 即可替换 Neovim 首页默认插画。

## 系统部署

### `studio`（Live ISO 整盘安装）

> [!WARNING]
> `hosts/studio/disko.nix` 会清空目标整盘，请先通过 `ls -l /dev/disk/by-id/` 核对磁盘 ID，再填入 `device`。

```sh
# 1. 分区、创建 Btrfs 子卷与 @root-blank 快照并挂载到 /mnt
sudo nix --experimental-features "nix-command flakes" run .#disko -- \
  --mode destroy,format,mount ./hosts/studio/disko.nix

# 2. 写入持久化用户密码哈希（users.mutableUsers = false）
sudo install -d -m 0700 /mnt/persist/secrets
mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
sudo chmod 0600 /mnt/persist/secrets/password

# 3. 生成无文件系统定义的 hardware.nix 并安装
sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/studio/hardware.nix
sudo nixos-install --flake .#studio \
  --option extra-substituters "https://cache.numtide.com https://uontabc.cachix.org" \
  --option extra-trusted-public-keys "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY="
```

<details>
<summary>首次启动后按需开启：Secure Boot / Vaultix / Git SSH 签名</summary>

- **Secure Boot（Lanzaboote）**：`sudo sbctl create-keys` → 在 `hosts/studio/default.nix` 开启 `my.boot.secureBoot.enable = true` 并 `nh os switch` → BIOS 切至 Setup Mode → `sudo sbctl enroll-keys --microsoft` 并启用 Secure Boot。
- **Vaultix（YubiKey / 多主机密钥）**：在 `flake.nix` 填入 `flake.vaultix.identity`（可加离线 `extraRecipients`）→ 目标主机导入 `inputs.vaultix.nixosModules.default` 并配置 `vaultix.settings.hostPubkey` → 使用 `nix run .#vaultix.app.x86_64-linux.edit` / `renc` 管理密文并提交 `secrets/cache/<host>/`；声明 `vaultix.secrets."user-password"` 与 `vaultix.beforeUserborn = [ "user-password" ]` 即可接管用户密码。
- **Git SSH 签名**：设置 `my.user.sshSigningKey`（支持密钥路径，或 `ssh-*` / `sk-ssh-*` / `ecdsa-sha2-*` 内联公钥并自动生成 `allowed_signers`）。

</details>

### `core`（Windows NixOS-WSL）

```powershell
# PowerShell：导入 NixOS-WSL 发行版
wsl --install --from-file nixos.wsl --name core --location D:\WSL\core
wsl -d core
```

```sh
# 初始 nixos 会话中切换至 .#core
sudo nixos-rebuild switch --flake github:uontabc/nixos-config#core \
  --option extra-substituters "https://cache.numtide.com" \
  --option extra-trusted-public-keys "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
```

在 PowerShell 执行 `wsl --shutdown && wsl -d core` 使默认用户 `uontabc` 生效，再克隆仓库至 `~/nixos-config`。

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
