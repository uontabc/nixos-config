# KDE 桌面配置管理

桌面只启用 KDE Plasma Wayland，终端为 Ghostty。NixOS 负责系统设施和软件包；
用户配置由 `users.users.<用户名>.maid` 声明、部署。Niri 及其专用的 Noctalia、
Kanshi、按键显示服务、补丁和 Xwayland Satellite 输入已移除。

nix-maid 使用 `~/.config/... → ~/.local/state/nix-maid/static-... → 来源`
的链接链；不要手工替换这些管理链接，也不要编辑 `/nix/store` 文件。

| 配置 | 仓库入口 | 部署位置 |
| --- | --- | --- |
| KDE Plasma | `kde/default.nix`、`kde/_theme.nix`、`kde/layout.js`、`kde/wallpaper.svg` | `~/.config/{kdeglobals,kwinrc,breezerc,...}`；Bluney Mist 配色 / 全局主题 / 壁纸包 |
| Ghostty | `ghostty.nix` | `~/.config/ghostty/config.ghostty`、`themes/bluney-light` |
| GTK / Qt / 光标 | `gtk-qt.nix` | GTK 2/3/4 设置与静态 CSS；Qt 使用 KDE 平台主题 |
| Fcitx5 | `input-method.nix`、`kde/default.nix` | Fcitx5/Rime 设置；KWin Wayland 输入法连接 |
| 默认应用 | `apps.nix`、`gtk-qt.nix`、`kde/default.nix` | Dolphin、Zen、Ghostty 和 Telegram 关联 |
| VS Code | `vscode/default.nix`、`vscode/_appearance.nix`、`vscode/_package.nix` | Bluney Light、共享字体、可写设置和声明式插件 |

所有静态配色复用 `lib/theme.nix`，不再依赖单独的主题生成守护进程。Rime 学习
数据、浏览器配置档、登录凭据等运行数据不作为静态配置覆盖，也不导入公开的
Nix store。

## 登录与精简 KDE

- 保留 tuigreet 文本登录界面，登录命令固定为 `startplasma-wayland`，不会恢复
  旧的 Niri 会话；不启用自动登录。
- **Bluney Mist / 雾蓝山岚**：沿用 Hanekokoro 字体、Tela 图标、Bibata 光标和
  Breeze 控件 / 窗口装饰，浅雾蓝底色搭配蓝紫山景，不安装第三方装饰插件。
- 原创 `kde/wallpaper.svg` 复用 `lib/theme.nix` 调色板，构建为 3840×2160 PNG
  及壁纸选择器缩略图；多屏使用同一壁纸，等比例裁剪。
- 首次登录创建一条 48px、居中、自适应内容宽度的悬浮半透明底栏，固定
  Ghostty、Dolphin 和 Zen；时钟显示日期和星期。已有布局不会因重建被重置。
- 无窗口边框、小号标题栏按钮、柔和蓝灰阴影；启用低强度背景模糊和适度动画，
  不使用晃动窗口等花哨特效。关闭背景对比度、启动闪屏、会话应用恢复及 Baloo 索引。
- 不启用 KDE PIM、远程桌面和屏幕键盘；不安装 Konsole、Kate、Elisa 等可选
  应用。保留 Dolphin、Ark、Gwenview、Okular、Spectacle 和系统设置。
- 文件选择、屏幕共享及钱包 portal 使用 KDE；Qt 不再使用 qt5ct/qt6ct。
- GTK 静态 CSS 由 nix-maid 管理，禁用 KDE GTK 同步模块以免互相覆盖。

`kdeglobals`、`kwinrc` 等 KConfig 文件通过 `lib/maid-config-file.nix` 准备
**可写的默认副本**。源配置不变时保留应用修改；声明改变后会采用新的默认副本，
因此应用配置前应留意自己的界面调整。

### 给当前会话应用外观

安装主题包后，在 Plasma 会话中以普通用户执行：

```sh
bluney-apply
```

该命令自动将当前外观配置（解析 nix-maid 链接后的快照）备份到
`~/.local/state/kde-style-backups/<时间戳>/config/`，再应用与 Nix 声明一致的
配色、字体、装饰和壁纸，并美化第一条面板。不重启 Plasma、不注销、不重建
系统，也不修改输入法、虚拟桌面和应用快捷键。已有的额外面板及小部件不会删除；
重复执行不会添加重复面板或小部件。会重新设置第一条面板的三个固定应用和
`Alt+F1` 启动器快捷键。

只想预览、不应用其他未提交的系统改动时：

```sh
nix build --out-link /tmp/bluney-preview path:.#checks.x86_64-linux.kde-theme
/tmp/bluney-preview/bin/bluney-apply
```

原壁纸图片和备份都不会删除。备份含 `plasma-org.kde.plasma.desktop-appletsrc`
和 `plasmashellrc`，需要完整恢复面板时应先停止 Plasma Shell，再恢复这两个文件，
避免运行中的 Shell 覆盖备份；恢复 nix-maid 管理的文件时应写回可写目标，不替换链接。

## VS Code

`vscode/` 将官方 VS Code、Bluney Light 主题和插件一起打包。主题及集成终端
复用 `lib/theme.nix` / `lib/themes/bluney/palette.json`，字体与 Ghostty 一致；
使用原生 KDE 标题栏和 Material Icon Theme，不强行启用 Vim 键位或保存时格式化。

插件覆盖 Nix（nil / nixfmt）、direnv、Python（Pylance / Ruff / debugpy / 环境管理）、Rust、
C/C++（clangd）、TOML、YAML、Prettier，以及简体中文语言包。语言工具链仍由
项目 devshell 提供；先 `direnv allow`，也可进入 `nix develop` 后运行 `code .`。
未配置 Rust/C++ devshell 的目录不会自动下载对应语言服务器。

`Code/User/settings.json` 由 `lib/maid-config-file.nix` 部署为私有可写副本。
源声明不变时保留界面修改；修改 `_appearance.nix` 中的默认设置后会生成新副本，
应用前应备份希望保留的本地调整。中文界面可在命令面板执行
`Configure Display Language`，选择简体中文后重启 VS Code。

插件位于只读的 Nix store，版本由 `flake.lock` 固定，关闭插件自动更新。
增删插件请修改 `_package.nix` 中的 `extensions` 列表，而不是在市场里安装；
微软/GitHub 账号凭据和 Settings Sync 数据不纳入配置。

临时用户安装与系统模块使用同一份包。系统重建并进入新系统后，确认
`/run/current-system/sw/bin/code` 存在，再执行 `nix profile remove vscode-desktop`，
即可交回系统配置统一管理，避免用户 profile 中的旧版本长期遮蔽系统版本。

```sh
cd ~/nixos-config
nix build --no-link path:.#checks.x86_64-linux.vscode-config
# 无需切换整个系统即可安装同一份主题/插件包（首次安装时使用）。
nix profile install path:.#vscode-desktop
# 仅查看生成的设置，不自动覆盖正在使用的设置文件。
nix build --out-link /tmp/vscode-settings path:.#vscode-settings
```

## Ghostty 快捷键

- `Ctrl+Shift+O`：左右分屏；`Ctrl+Shift+E`：上下分屏。
- `Ctrl+Alt+H/J/K/L` 或 `Ctrl+Alt+方向键`：向左/下/上/右切换分屏。
- `Ctrl+Alt+Tab`：下一个分屏。
- `Ctrl+Shift+Enter`：放大当前分屏 / 恢复。
- `Ctrl+T`：下一个标签页；`Ctrl+Shift+T`：新建标签页并继承工作目录。
- `Ctrl+Shift+,`：重新加载 Ghostty 配置。

保留 Hanekokoro Mono、13pt 字号、Noto 中文字符及 Nerd Font 图标映射。Kitty
特有的 Python 标签栏和光标动画不移植，使用 Ghostty 原生标签页和分屏。
`window-decoration = server` 由 KWin 绘制 KDE 标题栏及窗口按钮，不禁用窗口装饰。
以上快捷键操作的是同一个窗口内的标签页/分屏；不同应用窗口使用 KDE 快捷键。

Fcitx5 英文键盘模块默认占用 `Ctrl+Alt+H/J`；`input-method.nix` 将其改为
`Ctrl+Alt+Shift+H/J`，不关闭中文输入。修改后重载键盘插件：

```sh
busctl --user call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 ReloadAddonConfig s keyboard
```

KWin 的 `[Wayland] InputMethod` 选择 Fcitx5，同时禁用普通自启动，确保守护进程
由 KWin 使用专用输入法 socket 启动。GUI 中对应“系统设置 → 虚拟键盘 → Fcitx 5”。

## Steam / Gamescope

`gaming.nix` 启用系统 Gamescope，并将它加入 Steam 的 FHS 环境。不额外启用
独立 Steam 登录会话，不授予 `cap_sys_nice`；在 KDE 中按游戏嵌套运行即可。

Steam 库 → 右键游戏 → **属性 → 通用 → 启动选项**，任选一条：

```sh
# 默认分辨率，全屏。
gamescope -f -- %command%

# 1080p、60 FPS。
gamescope -w 1920 -h 1080 -W 1920 -H 1080 -r 60 -f -- %command%

# 720p 渲染，FSR 1 放大到 1080p。
gamescope -w 1280 -h 720 -W 1920 -H 1080 -F fsr -f -- %command%

# CS2 鼠标捕获兼容性测试：SDL 后端、相对鼠标、游戏使用嵌套 Xwayland。
gamescope --backend sdl --force-grab-cursor -w 1920 -h 1080 -W 1920 -H 1080 -f -- env SDL_VIDEO_DRIVER=x11 SDL_VIDEODRIVER=x11 %command%
```

小写 `-w/-h` 是游戏分辨率，大写 `-W/-H` 是输出分辨率，按显示器调整。
`%command%` 是 Steam 占位符，不要原样放进普通终端。CS2 不需要 `-insecure`；
不要无意中用 `-r 60` 限制高刷游戏。清空启动选项即可不经 Gamescope 运行。

## 内核与 NVIDIA

`NixOS-WorkTable` 使用 `linux-cachyos-latest-lto-zen4`，适配 Ryzen 9 8940HX。
保留 CachyOS release 输入独立的 nixpkgs pin，以便复用内核缓存；ZFS 继续使用
相同内核包集的 `zfs_cachyos`。

NVIDIA 按照 [NixOS Wiki 的指定版本方法](https://wiki.nixos.org/wiki/NVIDIA#Running_Specific_NVIDIA_Driver_Versions)，
使用**主 nixpkgs** 的 `nvidiaPackages.mkDriver` 固定官方 **620.73.04**，开源内核模块、
设置工具和持久化服务也使用相同版本，并记录安装包与源码的校验哈希。
为保留 CachyOS 内核的独立 pin，使用 `pkgs.linuxPackagesFor` 将驱动绑定到该内核。
这里显式设置 `hardware.nvidia.package`，不再通过 `hardware.nvidia.branch` 选版本；
后续更新 flake 输入不会自动更新这个驱动版本，升级需同时更新版本号及配套哈希。
Wiki 的版本选择本身不控制二进制缓存。按本配置“不走 lantian”的额外要求，
驱动、开源内核模块、设置工具及持久化服务连同各自源码均禁用
二进制缓存替代，从 NVIDIA 官方下载站或 NVIDIA 官方 GitHub 仓库获取源码/安装包，
在本地构建；不再从 `cache.lantian.pub` 获取 NVIDIA 包。已有本地 store 路径仍可复用，
构建依赖及 CachyOS 内核/ZFS 继续使用原有缓存。RTX 5060 继续使用开源内核模块；
不强制 PRIME 或全局库路径。

更新被锁定的内核及主 nixpkgs：

```sh
nix flake update nixpkgs nix-cachyos-kernel
```

## 应用与检查

```sh
cd ~/nixos-config
# path:. 包含尚未加入 Git 的新模块；重建也会应用其他未提交修改。
nix eval --raw 'path:.#nixosConfigurations.NixOS-WorkTable.config.system.build.toplevel.drvPath'
nix build --no-link path:.#checks.x86_64-linux.ghostty-config path:.#checks.x86_64-linux.kde-theme

# 内核/显卡切换优先写入下次启动，避免正在运行的桌面出现内核与驱动不匹配。
sudo nixos-rebuild boot --flake path:.#NixOS-WorkTable
# 保存工作后自行重启；新内核、驱动与 KDE-only 系统一起生效。

maid-check
systemctl --user status maid-activation.service maid-gsettings.service
```

检查包含 Ghostty 配置语法、共享调色板、KDE 主题结构、4K 壁纸与缩略图尺寸，
以及单屏/双屏、重复应用、保留自定义小部件及额外面板的脚本测试；
不替代实际重启、中文输入、显示器热插拔和游戏测试。旧 Niri/Noctalia 配置与
未提交改动已在迁移时备份到 `~/.local/state/kde-only-migration-backup/`。
