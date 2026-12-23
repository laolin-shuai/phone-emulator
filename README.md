# phone-emulator

在 Windows 上用 Google 官方的 Android Emulator 和 Android 16 Google Play 系统镜像，创建一个干净、无广告的 Pixel 8 虚拟设备。适合只想在电脑上使用 Google Play 商店、安装 ChatGPT 等应用，而不想安装完整 Android Studio 的场景。

> 本项目不是 Google 或 OpenAI 的官方项目。仓库只包含 PowerShell 脚本和文档，不包含 Android SDK、模拟器、Google Play 系统镜像、GMS、Play 商店或任何 APK。脚本会从 Google / Microsoft 的官方地址下载这些组件，使用者需要自行阅读并同意相应许可协议。

## 已验证环境

- Windows 10 22H2 64 位（Windows 11 64 位预期可用）
- 硬件虚拟化已开启，Windows Hypervisor Platform 已启用
- Android Emulator 37.3.10
- Android 16（API 36）Google Play `x86_64` 系统镜像
- Google Play 商店成功打开到 Google 账号登录页

![Play Store 登录页](docs/images/play-store-signin.png)

![Google 账号登录页](docs/images/google-signin.png)

以上截图来自测试运行，未登录任何账号。

## 安装内容

- 便携版 JDK 17：Microsoft Build of OpenJDK，失败时回退到 Eclipse Temurin
- Android SDK 命令行工具、`platform-tools`、Android Emulator
- Android 16（API 36）Google Play `x86_64` 系统镜像，下载后校验 Google 索引中的 SHA-1
- AVD：`Pixel8_Android16_Play`，Pixel 8，默认 6 GB 内存、4 核、16 GB 数据分区

不使用第三方模拟器，不安装 Android Studio IDE，也不会自动安装任何 APK。

## 前提条件

- Windows 10 22H2 或 Windows 11，64 位 x64
- CPU 的 VT-x / AMD-V 已在 BIOS 中开启
- 管理员权限，仅用于启用 Windows Hypervisor Platform；可能需要重启
- 内存 8 GB 以上（推荐 16 GB 以上）。默认 AVD 使用 6 GB 内存，低内存电脑请用 `create-avd.ps1 -RamMB 4096` 重新创建
- 约 15–20 GB 可用磁盘空间
- Windows 自带 PowerShell 5.1+ 和 `curl.exe`
- 能访问 `dl.google.com`、`aka.ms`、`api.adoptium.net` 等下载地址。如果下载阶段也需要代理，请在运行脚本前设置 `HTTP_PROXY` / `HTTPS_PROXY`，或使用可直连这些地址的网络

运行脚本即表示你已阅读并同意 Google 的 [Android SDK License Agreement](https://developer.android.com/studio/terms)。

## 快速开始

### 1. 启用 Windows Hypervisor Platform

只需执行一次。用**管理员 PowerShell** 运行：

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All -NoRestart
```

如果提示需要重启，请重启电脑。即使你已经在使用 WSL2，仍然需要这个功能，模拟器才能使用 WHPX 加速。

### 2. 运行安装脚本

请用你平时登录 Windows 的账号运行以下命令，**不要**把安装脚本放进管理员窗口；它们默认安装到当前用户的 `%LOCALAPPDATA%\Android`。

```powershell
git clone https://github.com/laolin-shuai/phone-emulator.git
cd phone-emulator
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

首次运行会下载约 3 GB 内容，耗时取决于网络速度。`setup.ps1` 会依次执行：

1. `install-android-sdk.ps1`：下载 SDK 命令行工具和便携 JDK
2. `install-android-packages.ps1`：安装 `platform-tools` 和模拟器
3. `install-system-image.ps1`：下载、校验并解压 Google Play 系统镜像
4. `create-avd.ps1`：创建并配置像素设备

也可以单独运行每一步。例如：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-android-sdk.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\install-android-packages.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\install-system-image.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\create-avd.ps1
```

### 3. 检查硬件加速

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -accel-check
```

正常情况下会看到类似：

```text
WHPX(10.0.19045) is installed and usable.
```

### 4. 启动模拟器

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd Pixel8_Android16_Play -netdelay none -netspeed full
```

第一次开机可能需要 1–2 分钟。打开 Google Play 商店后，使用你自己的 Google 账号登录（需要完成两步验证），再安装需要的应用。

## 网络与代理

模拟器进程不会自动继承 Windows 的“Internet 选项”系统代理。如果你所在网络无法直连 Google，需要同时处理两层代理：

1. **模拟器启动参数**：让模拟器的外网连接经过宿主机代理，例如：

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd Pixel8_Android16_Play -http-proxy 127.0.0.1:7890
   ```

2. **Android 全局代理**：模拟器开机后，让 Play 商店等 Android 应用把域名交给代理解析：

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" shell settings put global http_proxy 10.0.2.2:7890
   ```

   将 `7890` 换成你宿主机代理的端口。`10.0.2.2` 是模拟器内访问宿主机回环地址的特殊地址。

在测试中发现，只加 `-http-proxy` 时 Google 登录页可能一直停在 “Checking info…”，同时设置 Android 全局代理后才正常加载。全局代理设置保存在 AVD 内，重启后会保留；如果更换代理端口，需要同时更新启动参数和这条全局代理设置。

清理全局代理：

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" shell settings delete global http_proxy
```

注意：你使用的代理必须支持 HTTP `CONNECT`，并且允许访问 Google 相关域名。代理地址、端口和规则由使用者自行配置，本项目不附带任何代理软件或配置。

## 附加文档

- [Extended Controls 中文对照表](docs/extended-controls.zh-CN.md)：模拟器宿主机英文控制窗口的中英对照说明。

## 用 Google Play 订阅 ChatGPT

1. 在模拟器里打开 Play 商店，登录你自己的 Google 账号。
2. 搜索 **ChatGPT**，确认开发者显示为 **OpenAI**，安装并打开。
3. 在 ChatGPT App 里登录你要升级的 ChatGPT 账号。
4. 点击升级，支付方式选择 **Google Play**，按页面提示确认付款。

订阅成功后，订阅同时关联到付款的 Google 账号和对应的 ChatGPT 账号；可在 Play 商店的“付款和订阅”中管理。网页端或桌面端登录同一个 ChatGPT 账号即可日常使用，不需要一直开着模拟器。Codex 包含在 ChatGPT Plus / Pro 等付费计划中，并没有单独的 Codex 订阅。

Google Play 的购买地区由 Google 账号和付款资料决定。请使用自己的真实账号和地区，保持账号、付款资料、网络出口地区一致，并遵守 Google Play、OpenAI 的服务条款及当地法律。本项目不提供绕过地区限制、支付验证、代充或规避风控的方法，也不保证 Google Play 付款一定成功。

## 常见问题

**模拟器启动时报错 `x86_64 emulation currently requires hardware acceleration`**

确认 BIOS 中已开启虚拟化，并在 Windows 中启用了 `HypervisorPlatform`；然后运行 `emulator.exe -accel-check` 检查。

**Play 商店登录一直停在 “Checking info…”**

按上面的“网络与代理”同时设置 `-http-proxy` 和 Android 全局代理；确认代理可以访问 `accounts.google.com`、`play.google.com`，然后关闭模拟器重新启动。

**脚本提示无法运行 / 执行策略限制**

使用 `powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1`；这只会对本次运行的进程生效，不会修改系统执行策略。

**`sdkmanager` 或下载过程失败**

先确认能访问 `dl.google.com`。需要代理时，先设置 PowerShell 的 `HTTP_PROXY` / `HTTPS_PROXY`（例如 `$env:HTTPS_PROXY = 'http://127.0.0.1:7890'`），再重新运行失败的那一步。

**需要安装完整 Android Studio 吗？**

不需要。本项目使用 Google 官方的独立模拟器和 SDK 命令行工具，和 Android Studio 里的 AVD 使用同一套模拟器引擎与 Play 系统镜像。只有当你要开发、编译 Android 应用，或需要图形化管理多个 AVD/快照时，才有必要安装 Android Studio。

**Google Play 镜像能 root 吗？**

不能。Google Play 系统镜像按设计不支持 root，这是为了保持 Play 商店的完整性。需要 root 的场景请使用非 Play 的 Google APIs/AOSP 镜像，但那不在本项目范围内。

**同一订阅能在另一台电脑用吗？**

订阅跟随账号，不跟随电脑。换电脑时不需要复制 AVD 或账号数据；直接在网页/桌面端登录同一个 ChatGPT 账号即可。若要在另一台电脑上也使用 Play 商店管理订阅，则按本项目重新安装，并用同一个 Google 账号登录。不要复制已登录的 AVD 数据，也不要共享给他人。

## 仓库结构

```text
scripts/
  setup.ps1                    # 依次执行全部步骤
  install-android-sdk.ps1      # JDK + Android SDK 命令行工具
  install-android-packages.ps1 # platform-tools + emulator
  install-system-image.ps1     # 下载、校验、解压 Google Play 系统镜像
  create-avd.ps1               # 创建 Pixel 8 AVD
docs/images/                   # 测试截图
```

## 声明与许可

- 本项目不是 Google、OpenAI 或其关联公司的官方项目，也未获得它们的背书。
- Android、Google Play、Google Play 标志是 Google LLC 的商标；ChatGPT、Codex、OpenAI 是 OpenAI 的商标。仅用于说明兼容性。
- 本项目只包含自动化脚本和文档；所有下载的组件分别受 Google Android SDK License、Microsoft OpenJDK / Eclipse Temurin 等第三方许可约束。
- 请仅使用你本人合法拥有的账号，并遵守所在地区法律法规、Google Play 与 OpenAI 的服务条款。不要将本项目用于未经授权的账号访问、支付欺诈或规避风控。
- 本项目按“现状”提供，不提供任何明示或暗示的担保。使用风险由你自行承担。

本项目代码与文档采用 [MIT License](LICENSE)。
