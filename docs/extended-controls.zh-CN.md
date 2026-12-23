# Android Emulator Extended Controls 中文对照表

适用于本项目的 Android Emulator 37.3.10（Windows）。`Extended Controls` 是**模拟器宿主机程序**的窗口，不是 Android 虚拟设备内部的设置界面。该窗口目前只有英文，本表用于中英文对照，不能在窗口内切换语言。

> Android 系统语言（设置 → 系统 → 语言和输入法）只影响虚拟设备内部，和这个窗口无关。本窗口没有语言设置，也不建议修改官方模拟器二进制。

官方参考：[Extended controls, settings, and help](https://developer.android.com/studio/run/emulator-extended-controls)

## 打开方式

模拟器右侧工具栏 → **More**（⋮ 或 …）→ **Extended Controls**。

## 左侧导航

| 英文 | 中文 | 作用 |
|---|---|---|
| Displays | 显示器 | 添加/配置最多两个额外虚拟屏幕，测试多屏应用 |
| Cellular | 移动网络 | 模拟移动网络类型、信号强度、数据状态等 |
| Battery | 电池 | 设置电量、充电器连接、电池健康与状态 |
| Location | 位置 | 设置 GPS 位置，加载/保存 GPX/KML 路线等 |
| Phone | 电话 | 模拟来电等电话相关状态 |
| Directional pad | 方向键 | 模拟十字方向键，仅当 AVD 硬件配置支持 |
| Microphone | 麦克风 | 让虚拟设备使用宿主机麦克风；首次启用时系统可能请求麦克风权限 |
| Fingerprint | 指纹 | 模拟指纹触摸/录入（镜像与硬件配置支持时） |
| Virtual sensors | 虚拟传感器 | 模拟设备旋转、方向、运动等传感器 |
| Bug report | 错误报告 | 生成并保存模拟器错误报告 |
| Snapshots | 快照 | 保存、加载、删除快照及 Quick Boot 相关设置 |
| Record and Playback | 录制和回放 | 实际是屏幕录制，不是输入回放；可保存为 WebM/GIF |
| Settings | 设置 | 打开 General / Proxy / Advanced 标签 |
| Help | 帮助 | 打开扩展控件帮助 |

## Settings > General

| 英文 | 中文 | 说明 |
|---|---|---|
| Emulator window theme | 模拟器窗口主题 | Light（浅色）/ Dark（深色） |
| Screenshot save location | 截图保存位置 | 截图默认保存目录 |
| Send keyboard shortcuts to | 键盘快捷键发送到 | 默认 Emulator controls（模拟器控制） |
| Use detected ADB location | 使用检测到的 ADB 路径 | 让模拟器自动定位 adb |
| Enable clipboard sharing | 启用剪贴板共享 | 宿主机与虚拟设备共享剪贴板 |
| Show window frame around device | 在设备周围显示窗口边框 | 显示或隐藏设备外框 |
| Disable mouse wheel | 禁用鼠标滚轮 | 关闭滚轮输入 |
| Pause AVD when minimized | 最小化时暂停 AVD | 窗口最小化时暂停虚拟设备 |
| Emulator always on top | 模拟器始终置顶 | 窗口保持在最前面 |
| Disable Pinch-to-Zoom | 禁用双指缩放 | 关闭捏合缩放 |
| Reset Notification Preferences | 重置通知偏好设置 | 重置模拟器的通知设置 |
| Enforce keycode forwarding | 强制转发按键代码 | 将按键事件直接转发给虚拟设备 |

不同模拟器版本在这里可能有少量增加或删除，以实际窗口为准。

## Settings > Proxy

| 英文 | 中文 | 说明 |
|---|---|---|
| Use Android Studio HTTP proxy settings | 使用 Android Studio 的 HTTP 代理设置 | 跟随 Android Studio 的代理配置 |
| Use custom proxy settings / Manual proxy configuration | 使用自定义/手动代理配置 | 自行填写代理主机和端口（不同版本措辞可能不同） |
| HTTP proxy host | HTTP 代理主机 | 例如 `127.0.0.1` |
| Port | 端口 | 例如 `7890` |
| Bypass | 绕过/不使用代理 | 不走代理的地址列表 |
| Apply | 应用 | 保存并应用代理设置 |

这里的 Proxy 是模拟器程序自己的代理，不是 Android 虚拟设备内部的“全局代理”。本项目实际使用的组合是：启动参数 `-http-proxy` + 虚拟设备内的 `settings put global http_proxy`。

## Settings > Advanced

| 英文 | 中文 | 说明 |
|---|---|---|
| OpenGL ES renderer | OpenGL ES 渲染器 | 选择 Auto / ANGLE / Desktop native / Software 等（版本不同可能略有差异） |
| OpenGL ES API level | OpenGL ES API 级别 | Autoselect / Renderer maximum (up to OpenGL ES 3.1) / Compatibility (OpenGL ES 1.1/2.0) |

如果启动模拟器时没有特殊图形需求，保持默认即可。

## 常见子选项补充

### Battery（电池）

| 英文 | 中文 |
|---|---|
| Charge level | 电量 |
| Charger connection | 充电器连接类型 |
| Battery health | 电池健康：Good / Failed / Dead / Overvoltage / Overheated |
| Battery status | 电池状态：Unknown / Charging / Discharging / Not charging / Full |

### 其他常见英文

| 英文 | 中文 |
|---|---|
| Enable Host Microphone Access | 启用宿主机麦克风输入 |
| Start recording | 开始录制 |
| Stop recording | 停止录制 |
| Save | 保存 |
| Load | 加载 |
| Delete | 删除 |
| Apply | 应用 |
| Cancel | 取消 |

> 说明：`Extended Controls` 的界面是 Google 预编译模拟器的一部分，本项目只提供翻译对照，不修改官方模拟器文件。
