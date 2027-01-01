本仓库为nixos和nixpkgs配置管理 + win11的一些常用脚本工具

支持 NixOS系统管理；支持其他 Linux 发行版的nixpkgs；支持 macOS（nix-darwin）；支持构建可引导的 raw 镜像和外部 EFI。

## Hosts

- `wsl`：WSL2 的 NixOS 配置。
- `raw_os_core_img_creat`：生成 Raw OS 基础镜像和内、外部引导产物。
- `rawos_amd`、`rawos_intel`：通用 AMD、Intel 日用配置，包含对应的 IOMMU、KVM 和 VFIO 设置，以及 VMware tools。
- `rawos_amd_tb14p`：ThinkBook 14p Ryzen 7 6800H ES 工程机专用，在 `rawos_amd` 基础上加一个标签，为内置麦克风加载 ACPI 补充表。
- `iso_installer`：不含桌面用作重装系统或维护系统用的命令行live盘，主要用来服务器重做系统等。
- `homeConfigurations.linux`：Debian、Ubuntu 等基于 glibc Linux 的 standalone 配置。
- `darwinConfigurations.macos-x86`：macOS 配置，软件由 Nix 接管（nix-darwin + home-manager，图形软件经 Homebrew cask 安装到应用程序文件夹）。

## 常用命令

### 应用 NixOS 配置

```bash
# 应用 NixOS 配置
sudo nixos-rebuild switch --flake .#wsl
sudo nixos-rebuild switch --flake "path:$PWD#rawos_amd_tb14p" --option substituters https://cache.nixos.org
# 在其他发行版 nix home-manager standalone
nix build .#homeConfigurations.linux.activationPackage
./result/activate
# 或
home-manager switch --flake .#linux
# 应用 macOS 配置
sudo darwin-rebuild switch --flake .#macos-x86
```

### 维护 ISO

维护 ISO 的下载、SHA256 校验和启动说明见[维护 ISO 与自动发布](docs/维护ISO与自动发布.md)。GitHub Actions 支持手动构建发布，并在每周检测默认分支变化后自动构建。

### Raw OS

Raw OS 使用 NixOS 的 `make-disk-image.nix` 构建包含完整启动链的 `nixos.raw`。镜像可在虚拟机中启动、写入磁盘或 U 盘启动，也可由外部 EFI 直接引导 NTFS 分区上的 `OS-img/nixos.raw`。日用配置按机器选择 `rawos_amd`、`rawos_intel` 或 `rawos_amd_tb14p`。

Raw OS 的构建、部署和运行时更新命令统一维护在 [Raw OS 主文档](docs/RawOS说明.md#raw-os-build-and-deploy)。

- [Raw OS 主文档](docs/RawOS说明.md)
- [Raw OS 引导架构与 UKI 说明](docs/RawOS引导架构与UKI说明.md)
- [Raw OS 测试和验证方法](docs/RawOS测试与验证方法.md)

## 功能调度

`app_and_modules_list.nix` 统一管理模块清单和 tag 白名单。`flake.nix` 使用 `mkHost` 为 NixOS 和传统 Linux 按 tag 加载模块。

- `homeConfigurations.linux` 只使用 `standaloneLinux` 一个 tag。各模块在自身加载条件中直接判断 `standaloneLinux`，不再将其扩展为隐含的功能 tag。
- `standaloneLinux` 下的防火墙、sshd、Docker 和驱动等系统配置由目标发行版管理。

<a id="security-secrets"></a>

## 敏感信息

本仓库使用 transcrypt 管理敏感信息。敏感真值集中放置在 `security/_protected/`，提交到仓库的内容受到 transcrypt 加密保护；工作区解密后的文件仅供本地使用。

新克隆仓库后，在仓库根目录执行`transcrypt -c aes-256-cbc` 然后输入密码解密，如果已经解密可以重新加密。

首次解密可能有路径紊乱，可在解密后首次运行构建命令的时候 --flake参数类似 `--flake "path:$PWD#rawos_amd" ` 的命令，通过`path`明确指定路径，避免nix默认使用/nix/store/xxx-source的未解密的文件导致的紊乱

### 如果没有密码

nix会自动根据`cat security/_protected/isDecryptedCheckFileLen.txt`判断是否解密，未解密时自动使用 `security/placeholder_files/` 中的占位文件完成系统构建。

- 不影响系统构建和日常使用
- mihomo配置文件中的订阅地址为占位符
- 环境变量中的敏感token/key等为占位符
- pi等配置为占位符
- rclone 等文件的配置为占位符

如何自己加密：

```bash
# 用占位文件覆盖加密的文件
cp -rf security/placeholder_files/. security/_protected/
# 编辑 security/_protected/ 下的文件 为自己的
# ....
# 加密
transcrypt
# 推送到自己的git
```

### 敏感文件约束

- 真实敏感文件只能放在 `security/_protected/`，占位文件放在 `security/placeholder_files/`。
- 新增敏感文件后，必须确认 `.gitattributes` 使用 `filter=crypt diff=crypt merge=crypt`，不得把真实敏感值放入源码、flake、模块、脚本、文档、示例或构建产物。
- transcrypt 密码只能由使用者交互输入并保存在本地 Git 配置中，不得提交密码、解密后的副本或临时导出文件。
- 提交前必须检查 transcrypt 属性和暂存区内容；如果凭据曾进入 Git 历史，必须先轮换凭据，再清理历史并确认远程仓库不再保留旧对象。
- 非敏感环境变量只在 `modules/system/env_manager.nix` 的 `envVars` 中定义；敏感环境变量只在 `security/_protected/sensitive_env.nix` 中定义，并在 `security/placeholder_files/sensitive_env.nix` 中使用脱敏占位值。

## 目录结构

```text
├── docs/                      # 项目文档
│   ├── 开发规范.md
│   ├── RawOS说明.md
│   ├── 系统与Nix设置说明.md
│   └── NixOS安装说明.md
├── flake.nix                  # 入口，定义 inputs、NixOS 与 home-manager 输出
├── flake.lock                 # Flake inputs 锁定文件
├── .gitattributes             # Git 属性及敏感文件加密规则
├── .gitignore                 # Git 忽略规则
├── global_setting_vars.nix    # 全局配置变量集中定义（路径、代理、密钥、字体等）
├── app_and_modules_list.nix  # tag 白名单和统一的模块调度
├── dev-env/                   # 项目级开发环境模板
├── dotfiles/                  # 集中存放由 Nix 软链接管理的非敏感配置文件
├── machine/                   # 机器配置
│   └── 机器配置说明.md        # 机器配置说明
│   ├── raw_os/                # Raw OS 核心和工作环境配置
│   └── wsl.nix                # WSL 入口，导入 nixos-wsl 模块
├── modules/
│   └── 系统与Nix设置说明.md   # 系统与 Nix 设置说明
│   ├── desktop/               # 桌面会话：Wayland、Umbriel、锁屏、Waybar、截图及相关配置
│   ├── term/                  # Shell、终端、命令行工具和 Shell 配置
│   ├── services/              # SSH、定时任务、数据库、虚拟化、网络服务和其他系统服务
│   ├── apps/                  # 浏览器、即时通信、文件管理、办公、媒体、兼容层和远程工具
│   ├── dev/                   # 开发环境、编辑器、Git、语言运行时和开发工具
│   ├── input-method/          # fcitx5、Rime 和语音输入配置
│   └── ai/                    # AI 工具、模型配置、MCP、Pi 和 skills
├── security/                  # 敏感文件目录，规则见 docs/敏感信息说明.md
├── script/                    # 自动化脚本和辅助程序
├── static_file/               # 壁纸、图标、头像和其他静态资源
├── kvm-config/                # 虚拟机脚本、固件和虚拟机配置
├── win11/                     # Windows 11 相关配置和脚本
└── docs/NixOS安装说明.md      # NixOS 安装说明
```

## 特殊文件

```text
dotfiles/nvim_init_zero_plus.lua   # 无插件但是有外部依赖的一个基本完整的功能的nvim配置
dotfiles/brush_minimal*            # brush 无外部依赖 的一个功能基本齐全的brush的配置
```
```
