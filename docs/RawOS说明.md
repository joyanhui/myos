# Raw OS

Raw OS 使用 NixOS 构建 GPT raw 镜像。镜像可以直接写入磁盘启动，也可以放在 NTFS 分区中，由宿主 ESP 上的外部固定 EFI 启动。

本文件是 Raw OS 的构建、部署和更新主文档。其他 Raw OS 文档只说明架构或测试方法，不重复维护构建命令。

<a id="raw-os-build-and-deploy"></a>

## 构建与部署

### host配置职责

- `raw_os_core_img_creat`
  - 基础镜像构建配置。
  - 生成初始 `nixos.raw`。
  - 为 raw 内部生成 `rawOsBootEfi`、菜单文件和初始 UKI。
  - 生成与硬件平台无关的基础系统，不包含完整日用环境，只有基本的的常用工具。
- `rawos_amd`、`rawos_intel`
  - 运行在 Raw OS 基础上的通用 AMD、Intel 工作环境配置。
  - 根据 `amd` 或 `intel` tag 启用对应的 IOMMU、KVM 和 VFIO 设置。
  - 用 `nixos-rebuild switch` 更新运行中的系统和 raw 内部 ESP。
- `rawos_amd_tb14p`
  - 仅用于 ThinkBook 14p Ryzen 7 6800H ES 工程机（BIOS `J6CN48WW`）。
  - 复用 `rawos_amd` 的配置，只增加 `rawos_amd_tb14p` tag，在 initrd 前置 ACPI 补充表，为内置数字麦克风提供 `AcpDmicConnected` 属性。

### 产物和职责

| 产物                   | 构建来源                                            | 部署位置                                | 用途                             | 普通系统更新是否更新       |
| ---------------------- | --------------------------------------------------- | --------------------------------------- | -------------------------------- | -------------------------- |
| `nixos.raw`            | `raw_os_core_img_creat.config.system.build.image`   | 目标磁盘，或 NTFS 的 `OS-img/nixos.raw` | raw 系统镜像                     | 不直接更新；替换镜像时更新 |
| `rawOsExternalBootEfi` | `system.build.rawOsExternalBootEfi`                 | 宿主 ESP 的自定义 EFI 路径              | 搜索并加载 NTFS 中的 raw 镜像    | 否                         |

`nixos.raw` 内部包含 `rawOsBootEfi`、raw 内部菜单和 UKI：

```text
EFI/BOOT/BOOTX64.EFI
EFI/NixOS/raw-os/grub.cfg
EFI/NixOS/raw-os/nixos-current.efi
EFI/NixOS/raw-os/nixos-generation-*.efi
```


<a id="raw-os-initial-build"></a>

### 构建nixos.raw

以下命令是 Raw OS 初始构建的命令。构建完成后，命令会输出镜像目录，请从该目录手动复制 `nixos.raw`
到目标目录（宿主机的NTFS分区）：

```bash
nix build --no-link --print-out-paths .#nixosConfigurations.raw_os_core_img_creat.config.system.build.image
```

例如，若输出目录为 `/nix/store/...-nixos-disk-image`，执行：

```bash
cp --reflink=auto /nix/store/...-nixos-disk-image/nixos.raw /mnt/d/OS-img/nixos.raw
```

构建得到的 raw 镜像内部已经包含：`EFI/BOOT/BOOTX64.EFI  EFI/NixOS/raw-os/grub.cfg  EFI/NixOS/raw-os/nixos-current.efi  EFI/NixOS/raw-os/nixos-generation-1.efi`

<a id="raw-os-external-efi-build"></a>

### 构建外部固定 EFI(nixos-img.efi)

外部EFI用来在物理机器上搜索NTFS分区的nixos.raw并完成物理启动nixos。只在首次处理物理机引导时候构建和部署：

```bash
machine/raw_os/docs_script/creat-rawOsExternalBootEfi.sh -o ./nixos-img.efi
```

或者直接使用本仓库的 ` machine/raw_os/docs_script/nixos-img.efi`

将 `nixos-img.efi` 复制到宿主 ESP/EFI分区，例如：`EFI/NixOS/nixos-img.efi` 或 `EFI/BOOT/nixos-img.efi` 。

在win下可以使用DiskGenius找到自己的ESP分区把这个文件复制过去，然后用DiskGenius的工具里面的UEFI管理功能新增一个启动项指向这个文件。

外部启动链路和文件职责见：[Raw OS 引导架构与 UKI 说明](RawOS引导架构与UKI说明.md)。

### 直接写盘启动(写到U盘或者硬盘方式)

将 `nixos.raw` 写入目标磁盘后，UEFI 会从镜像内部的 `EFI/BOOT/BOOTX64.EFI` 启动：`sudo dd if=./nixos.raw of=/dev/<target-disk> bs=16M status=progress conv=fsync`

然后重启电脑，选择这个u盘/硬盘引导即可。此时不需要外部efi文件即可启动和正常安装的nixos系统一样使用。

### 使用物理机把nixos.raw模拟为一个真实的磁盘启动

- 把nixos.raw放到 物理机任意NTFS分区下的 /OS-img/nixos.raw
- 把外部efi`nixos-img.efi`放到物理机的ESP/EFI分区，并注册为UEFI引导项
- 开机选择这个新增的引导项启动,会自动完成如下启动流程
   - 搜索 `NTFS分区:/OS-img/nixos.raw`
   - 搜索物理机机上现有的Windows的引导文件
   - 加载nixos.raw内部efi分区的grub.cfg
   - 绘制一个 可以选择nixos不同generation 和 Windows 的可选启动菜单
   - 根据选择的启动项完成后续efi启动逻辑

### 虚拟机启动

`nixos.raw` 是标准格式的虚拟磁盘，主流虚拟机软件基本都能直接使用。

- VMware Workstation/ESXi：不能直接把 raw 文件当作虚拟磁盘，但可以创建 VMDK 映射它，客户机固件设置为 UEFI。
- VirtualBox：原生支持 raw 磁盘，把系统设置为 UEFI 启动即可。
- Hyper-V：先用 Arsenal-Image-Mounter 等工具把镜像挂载成物理磁盘，在磁盘管理里设为脱机，然后在第二代虚拟机的磁盘设置里选择这块物理硬盘；也可以用 `machine/raw_os/docs_script/additional-foot-to-raw-and-renameVHD.sh` 给 raw 文件加上 VHD 尾部并改名为 `.vhd`，第一代虚拟机可直接使用。
- QEMU：直接使用 `-drive format=raw`，固件位于 `kvm-config/firmware/`。

> 实测在未启用 Hyper-V/WSL 的机器上用 VMware 启动，关闭毛玻璃、复杂动画、动态壁纸等特效后，niri 桌面体验接近物理机。

<a id="raw-os-runtime-update"></a>

### Raw OS 内nixos-rebulid方法

在已启动的 Raw OS 内，从仓库根目录执行 `sudo nixos-rebuild switch --flake .#<host> --option substituters https://cache.nixos.org`。按机器替换 `<host>`：

- 通用 AMD：`rawos_amd`
- 通用 Intel：`rawos_intel`
- ThinkBook 14p 6800H ES 工程机：`rawos_amd_tb14p`

工程机切换到 `rawos_amd_tb14p` 后需重启才能加载 ACPI 补充表。重启后用 `cat /proc/asound/pcm` 确认出现 `DMIC capture`，再用 `wpctl status -n` 找到新录音源并试录。确认能录到人声后，在 Vinput 中选这个录音源，不要选 `.monitor`（音频回放）。若新启动代异常，可从启动菜单选上一代。


## 测试和扩容

- 测试和验收流程见：[Raw OS 测试和验证方法](RawOS测试与验证方法.md)。
- 引导链路、GRUB、UKI 和 initrd 服务说明见：[Raw OS 引导架构与 UKI 说明](RawOS引导架构与UKI说明.md)。
- raw 镜像扩容见：[raw 镜像扩容方法](Raw镜像扩容方法.md)。
