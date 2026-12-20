# nixos-config

[![CI](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/ci.yml)
[![Update Flake Lock](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml/badge.svg)](https://github.com/uontabc/nixos-config/actions/workflows/update-flake.yml)
![nixpkgs](https://img.shields.io/badge/nixpkgs-nixos--unstable-5277C3?logo=nixos&logoColor=white)
![Nix](https://img.shields.io/badge/Nix-Lix-7aa2f7)
![Theme](https://img.shields.io/badge/Theme-GitHub%20Light-0969da)

基于 Flake、`flake-parts`、Lix 与 Home Manager 的双主机 NixOS 配置，覆盖桌面主机 `studio` 与 WSL 开发环境 `core`。

---

## 主机清单

| 主机 | 平台与硬件 | 会话与显示 | 核心配置与工具 | `stateVersion` |
| --- | --- | --- | --- | --- |
| **`studio`** | 物理机（AMD Ryzen `amd_pstate=active` + NVIDIA 开源内核模块 `open = true`）、`disko` + Btrfs 无状态根 + `preservation` + `btrbk` 定时快照、`fwupd`、`pcscd`（YubiKey）、`lanzaboote`（按需开启）、100% `zstd` zram | `greetd` / `tuigreet` → `niri` + `xwayland-satellite`、`ashell`、`fuzzel`、`cliphist`、`udiskie`、`swaylock-effects`、`swayidle`、`kanshi`（`DP-1` 2560×1440@210Hz / `eDP-1` 2560×1600@240Hz） | Ghostty、Zen Browser、Bay Browser、VS Code、Nautilus、File Roller、Loupe、mpv、Zathura、KeePassXC、LocalSend、Telegram、QQ、OBS Studio、`rkdeveloptool-gui`、Steam + `dwproton-bin`、KVM/QEMU + libvirt + VFIO、`antigravity-cli`、`dsh` | `26.11` |
| **`core`** | Windows NixOS-WSL（`nixos-wsl`、GPU 驱动桥接 + `nvidia-smi`、`wl-clipboard` WSLg 剪贴板） | 无桌面会话（Zsh + Zellij） | Zsh、Starship、Yazi、Nixvim（`sixel` 看图）、`nix-index` + `comma`、`age` + `age-plugin-yubikey`、CLI 开发工具链、`antigravity-cli` | `26.05` |

---

## 核心技术栈

| 类别 | 实际配置 |
| --- | --- |
| **Nix 与缓存** | 跟踪 `nixpkgs/nixos-unstable`；使用 `pkgs.lixPackageSets.latest.lix`、`nh`、`direnv` + `nix-direnv`、`nix-ld`、`nix-index-database` + `comma`（`,` 临时运行未安装命令）；附加缓存 `https://cache.numtide.com`（`llm-agents.nix`）与 `https://uontabc.cachix.org`（[RKDevelopTool-GUI.nix](https://github.com/uontabc/RKDevelopTool-GUI.nix)、[bay-browser.nix](https://github.com/uontabc/bay-browser.nix) 与 `fcitx5-themes-candlelight`） |
| **存储、快照与安全 (`studio`)** | `disko` 整盘 GPT（2G ESP + Btrfs `NIXROOT`，`compress-force=zstd`）；子卷 `@root`、`@nix`、`@persist`、`@snapshots`、`@log` 与只读空快照 `@root-blank`；`initrd` 每次启动重置 `@root`（旧根保留 14 天），通过 `preservation` 持久化指定路径；`btrbk` 每小时给 `@persist` 创建只读快照（保留 `24h 7d 4w`，最短保留 2 天）；`fwupd` 固件更新、`pcscd` 智能卡服务；已接入 `vaultix`（支持 YubiKey 与多主机 rekey）与 `lanzaboote`（首次安装完成后按需开启） |
| **主题与输入法** | 统一 **GitHub Light Default** 亮蓝浅色色板（[modules/core/theme.nix](modules/core/theme.nix)：`#ffffff` / `#f6f8fa` / `#1f2328` / `#0969da`）；GTK `adw-gtk3`、Qt `qt5ct`/`qt6ct` Fusion、Zathura GitHub Light、图标 `Tela-light`、光标 `Bibata-Modern-Classic`、Fcitx5 Candlelight `macOS-light` + Rime 万象词库、字体 `Hanekokoro Sans/Mono` + `Noto CJK` + `Symbols Nerd Font Mono` |
| **桌面日常 (`studio`)** | 浏览器：**Zen Browser**（默认）+ **Bay Browser**（[bay-browser.nix](https://github.com/uontabc/bay-browser.nix)，独立 Flake 每日追踪上游并缓存）；媒体与文件关联：Nautilus + File Roller + Loupe（看图）+ mpv（Wayland 硬件解码）+ Zathura（PDF）；剪贴板历史 `cliphist`（`Mod+V` 呼出 Fuzzel 面板，支持图文）；移动存储 `udisks2` + `udiskie` 自动挂载与通知；KeePassXC 密码库；LocalSend 局域网互传（自动放行 53317 端口） |
| **Shell 与 CLI** | Zsh（`autosuggestion` + `syntaxHighlighting`）、Starship、Zoxide、FZF、Yazi（`y`）、`eza`、`bat`、`ripgrep`、`fd`、`btop`、`fastfetch`、`lazygit`、`ssh-agent`、Git SSH 签名支持（配置 `my.user.sshSigningKey` 即启用）、`gh`（已配置为 GitHub HTTPS 凭据助手）、`age` + `age-plugin-yubikey` |
| **编辑器** | **Neovim (`nixvim`)**：禁用 Python3/Ruby provider、`github-theme`（`github_light_default`）主题、`snacks.dashboard` 双栏主页 + `chafa` 渲图（自动读取 `~/Pictures/nvim-dashboard.{png,jpg,jpeg,webp,avif,svg}`，无图时回退内置 GitHub Light SVG）、`image.nvim`（`studio` 用 `kitty` / `core` 用 `sixel`）、`blink.cmp`、`treesitter`、`gitsigns`、`conform.nvim`、LSP（`nil_ls`、`lua_ls`、`clangd`、`rust_analyzer`、`gopls`、`ts_ls`、`bashls`）<br>**VS Code (`studio`)**：声明式扩展（`github.github-vscode-theme`、`nix-ide`、`direnv`、`rust-analyzer`、`clangd` 等）+ 可写种子 `settings.json` |
| **虚拟化 (`studio`)** | KVM/QEMU + `libvirtd` + `virt-manager` + `swtpm` + `virtiofsd` + AMD VFIO（`iommu=pt`）；`/var/lib/libvirt/images` 自动设置 `+C` 禁用 Btrfs CoW，并由 `libvirt-defaults` 自动初始化默认 NAT 网络与存储池 |
| **自动化 CI** | [.github/workflows/ci.yml](.github/workflows/ci.yml) 在每次推送到 `main` 或 PR 时自动校验 `flake`、`nixfmt --check`、6 项零警告、`vaultix` app 并构建双主机 `toplevel`；[.github/workflows/update-flake.yml](.github/workflows/update-flake.yml) 每天北京时间 **04:00**（`0 20 * * *` UTC）自动 `nix flake update`、执行全部校验与构建、推送本地自定义包到 `uontabc.cachix.org` 并推回 `main`；[.github/workflows/cache-packages.yml](.github/workflows/cache-packages.yml) 在 `overlays/**` 或 `flake.lock` 变更时快速构建并更新 Cachix；`rkdeveloptool-gui` 与 `bay-browser` 分别由独立仓库 [RKDevelopTool-GUI.nix](https://github.com/uontabc/RKDevelopTool-GUI.nix) 与 [bay-browser.nix](https://github.com/uontabc/bay-browser.nix) 定时构建并推送至 `uontabc.cachix.org` |

---

## 目录结构

```text
nixos-config/
├── .github/workflows/
│   ├── ci.yml                      # push / PR 校验 flake、nixfmt、零警告并构建双主机
│   ├── update-flake.yml            # 每日定时更新 flake.lock、校验并构建双主机 + 推送 Cachix
│   └── cache-packages.yml          # overlay 变更时快速构建并推送自定义包到 uontabc.cachix.org
├── flake.nix                       # Flake 输入、vaultix 配置、nixosConfigurations、packages、checks、apps、devShells、templates
├── flake.lock
├── hosts/
│   ├── studio/
│   │   ├── default.nix             # 桌面主机选项开关、Secure Boot 开关、显示器模式、kanshi 方案
│   │   ├── disko.nix               # 整盘 GPT + Btrfs 子卷（含 @snapshots）与 @root-blank 快照定义
│   │   └── hardware.nix            # 由 nixos-generate-config --no-filesystems 生成
│   └── core/
│       └── default.nix             # NixOS-WSL 主机配置（GPU 桥接、wl-clipboard、zellij、antigravity-cli）
├── modules/
│   ├── core/
│   │   ├── default.nix             # my.{user,boot,dev,llmAgents}、Lix、nix-index+comma、vaultix 默认项、lanzaboote、fwupd、pcscd
│   │   └── theme.nix               # GitHub Light Default 调色板、字体、图标与光标选项 (my.theme)
│   ├── hardware/
│   │   ├── default.nix             # AMD CPU (amd_pstate) 与 NVIDIA 开源驱动 (my.hardware.{amd,nvidia})
│   │   └── btrfs-persist.nix       # initrd rollback-root、preservation 持久化清单与 btrbk 定时快照
│   ├── desktop/
│   │   └── default.nix             # PipeWire、字体、Fcitx5/Rime、Portals、greetd、Niri、GUI 应用、LocalSend、Steam
│   ├── services/
│   │   └── virt.nix                # KVM/QEMU、libvirtd、virt-manager、VFIO 与默认网络/存储池
│   └── home/
│       ├── common.nix              # my.writableConfig、Zsh、Starship、Git SSH 签名、ssh-agent、Yazi、btop、Fastfetch
│       ├── neovim.nix              # Nixvim 声明式配置（github-theme、双栏主页、image.nvim、LSP）
│       └── desktop/
│           ├── default.nix         # 桌面 Home Manager 聚合入口
│           ├── niri.nix            # Niri 布局与快捷键、Ashell、Ghostty、Fuzzel、cliphist、udiskie、Swaylock/Swayidle/Kanshi
│           ├── environment.nix     # GTK 2/3/4、dconf、Qt5ct/Qt6ct、mpv、Zathura、Fcitx5、完整 MIME 默认关联
│           └── vscode.nix          # VS Code 扩展组合与可写 settings.json
├── overlays/
│   └── default.nix                 # fcitx5-themes-candlelight、QQ Wayland IME 包装
└── templates/
    ├── rust/                       # Rust devShell 模板（rustc、cargo、rustfmt、clippy、rust-analyzer、pkg-config）
    └── cpp/                        # C++ devShell 模板（cmake、ninja、gnumake、ccache、gdb、clang-tools）
```

---

## 日常维护与开发模板

### 检查、格式化与切换

新增 `.nix` 文件后需先运行 `git add -N .` 让 Git Flake 识别：

```sh
git add -N .
nix fmt                          # nixfmt-tree 格式化全部 .nix 文件
nix flake check --no-build       # 校验 Flake 输出与 nixfmt 格式检查

nh os test                       # 临时激活测试（重启回退）
nh os switch                     # 切换并设为默认启动项（按当前主机名匹配 studio / core）
nh os boot                       # 仅写入下次启动项
nh clean all --keep 5            # 清理旧 generation 并保留最近 5 个
```

### 开发 Shell 与项目模板

| 命令 | 说明 |
| --- | --- |
| `nix develop`（或别名 `dev`） | 进入仓库默认 Shell（`nixfmt`、`nil`、`nixos-anywhere`、`nh`） |
| `nix develop .#rust` / `.#cpp` | 直接进入内置 Rust 或 C++ 工具链 Shell |
| `nix flake init -t github:uontabc/nixos-config#rust` | 在当前目录初始化独立 Rust 项目 Flake（含 `.envrc`） |
| `nix flake init -t github:uontabc/nixos-config#cpp` | 在当前目录初始化独立 C++ 项目 Flake（含 `.envrc`） |
| `, <command>` | 通过 `comma` + `nix-index-database` 临时运行未安装的 Nix 包命令 |

> [!TIP]
> 将图片放到 `~/Pictures/nvim-dashboard.png`（同时支持 `.jpg` / `.jpeg` / `.webp` / `.avif` / `.svg`）即可替换 Neovim 主页左侧默认插画，重开 `nvim` 立即生效。

---

## 系统部署

### `studio`（Live ISO 整盘安装）

> [!WARNING]
> `hosts/studio/disko.nix` 采用整盘 GPT 布局，执行 `disko --mode destroy,format,mount` 会清空目标整盘。双系统务必先核对磁盘 ID，避免误选 Windows 磁盘。

1. 查看并把目标盘 ID 填入 `hosts/studio/disko.nix` 的 `device`（不要填分区路径）：

   ```sh
   ls -l /dev/disk/by-id/
   ```

2. 分区、建立 Btrfs 子卷与只读空快照 `@root-blank` 并挂载到 `/mnt`：

   ```sh
   sudo nix --experimental-features "nix-command flakes" run .#disko -- \
     --mode destroy,format,mount ./hosts/studio/disko.nix
   findmnt -R /mnt
   ```

3. 写入持久化用户密码哈希（`users.mutableUsers = false`）：

   ```sh
   sudo install -d -m 0700 /mnt/persist/secrets
   mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/password >/dev/null
   sudo chmod 0600 /mnt/persist/secrets/password
   ```

4. 生成不含文件系统定义的 `hardware.nix` 并安装（附带自定义缓存参数，首次安装即可直接拉取预编译包）：

   ```sh
   sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/studio/hardware.nix
   sudo nixos-install --flake .#studio \
     --option extra-substituters "https://cache.numtide.com https://uontabc.cachix.org" \
     --option extra-trusted-public-keys "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY="
   ```

5. **首次启动后按需开启进阶安全功能**：
   - **Secure Boot（Lanzaboote）**：执行 `sudo sbctl create-keys`（密钥自动持久化在 `/var/lib/sbctl`）→ 在 `hosts/studio/default.nix` 设置 `my.boot.secureBoot.enable = true` 并 `nh os switch` → BIOS 中切换 Secure Boot 为 Setup Mode → 执行 `sudo sbctl enroll-keys --microsoft` 并启用 Secure Boot。
   - **声明式密钥（`vaultix` + YubiKey / 多主机）**：
     1. 管理员端：`age-plugin-yubikey` 生成 YubiKey identity 文件并填入 `flake.nix` 的 `flake.vaultix.identity`（建议把离线备用 `age` 公钥加进 `extraRecipients`）；
     2. 每台主机端：在对应 `hosts/<host>/default.nix` 的 `imports` 中加入 `inputs.vaultix.nixosModules.default`，执行 `sudo age-keygen -o /persist/secrets/age-key.txt` 获取主机公钥并填入 `vaultix.settings.hostPubkey`；
     3. 运行 `nix run .#vaultix.app.x86_64-linux.edit -- ./secrets/user-password.age` 写入密文并执行 `nix run .#vaultix.app.x86_64-linux.renc` 生成 `secrets/cache/<host>/` 后提交；在主机声明 `vaultix.secrets."user-password"` 与 `vaultix.beforeUserborn = [ "user-password" ]` 即可自动接管用户密码。
   - **Git SSH 签名**：将公钥添加到 GitHub Signing Keys，并在主机配置或 `modules/core/default.nix` 中设置 `my.user.sshSigningKey = "~/.ssh/id_ed25519.pub";`（或直接填 `ssh-ed25519 AAAA...` 公钥字符串以自动生成 `allowed_signers`）。

### `core`（Windows NixOS-WSL）

1. 从 [NixOS-WSL Releases](https://github.com/nix-community/NixOS-WSL/releases) 下载 `nixos.wsl`，在 PowerShell 中导入并启动（目标目录需预先存在）：

   ```powershell
   wsl --install --from-file nixos.wsl --name core --location D:\WSL\core
   wsl -d core
   ```

2. 在初始 `nixos` 会话中直接按远程 Flake 切换至 `.#core`（附带 `cache.numtide.com` 以直接拉取 `antigravity-cli` 缓存）：

   ```sh
   sudo nixos-rebuild switch --flake github:uontabc/nixos-config#core \
     --option extra-substituters "https://cache.numtide.com" \
     --option extra-trusted-public-keys "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
   ```

3. 在 PowerShell 重启 WSL 使默认用户 `uontabc` 与主机名 `core` 生效，再克隆仓库到 `~/nixos-config`（`nh` 默认路径）：

   ```powershell
   wsl --shutdown
   wsl -d core
   ```

   ```sh
   git clone https://github.com/uontabc/nixos-config.git ~/nixos-config
   ```

---

## 快捷键速查

### Niri（`studio`）

| 快捷键 | 功能 | 快捷键 | 功能 |
| --- | --- | --- | --- |
| `Mod+T` / `Mod+Return` | 启动 Ghostty 终端 | `Mod+方向键` | 切换焦点列 / 窗口 |
| `Mod+E` | 在 Ghostty 中打开 Yazi | `Mod+Shift+方向键` | 移动列 / 窗口位置 |
| `Mod+D` | 打开 Fuzzel 应用启动器 | `Mod+Ctrl+Left` / `Right` | 切换显示器焦点 |
| `Mod+V` | 打开 `cliphist` 剪贴板历史 | `Mod+1..9` / `Mod+Shift+1..9` | 切换 / 移动列到工作区 1–9 |
| `Mod+L` | Swaylock 锁屏 | `Mod+R` / `Mod+C` | 切换预设列宽（50/70/85%）/ 居中当前列 |
| `Mod+Q` | 关闭当前窗口 | `Mod+-` / `Mod+=` | 调整列宽 ±10%（加 `Ctrl` 调高度） |
| `Mod+F` / `Mod+Shift+F` | 全屏 / 最大化列 | `Mod+[` / `Mod+]` | 合并或移出左侧 / 右侧窗口到当前列 |
| `Mod+O` / `Mod+Grave` | 切换工作区总览 | `Print` / `Shift+Print` / `Ctrl+Print` | 区域截图 / 截屏 / 截窗（存至 `~/Pictures/Screenshots`） |
| `Mod+Space` / `Mod+Shift+Space` | 平铺与浮动切换焦点 / 切换浮动 | `Mod+Shift+E` / `Ctrl+Alt+Delete` | 退出 Niri 会话 |
| `Mod+Shift+/` | 显示快捷键浮层 | | |

### Ghostty

| 快捷键 | 功能 |
| --- | --- |
| `Ctrl+Shift+O` / `Ctrl+Shift+E` | 向右 / 向下新建分屏 |
| `Ctrl+Alt+H/J/K/L` 或 `Ctrl+Alt+方向键` | 切换分屏焦点（`Ctrl+Alt+Tab` 循环切换） |
| `Ctrl+Shift+Enter` | 缩放 / 还原当前分屏 |
| `Ctrl+Shift+T` / `Ctrl+T` | 新建标签页 / 切换下一标签页 |
