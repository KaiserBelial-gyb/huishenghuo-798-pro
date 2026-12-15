# 惠生活798 Pro

基于液态玻璃（Liquid Glass）风格重设计的校园饮水客户端优化版，提供 Android APK 与原生 SwiftUI + WidgetKit iOS IPA 双端版本，拥有清爽界面、完整 4×1 / 4×2 桌面挂件与实时常用设备同步。

## 主要特性

- **液态玻璃 UI（FlClash 风格）**：全局半透明玻璃卡片、悬浮胶囊底栏、边缘到边缘沉浸式适配，精简页面冗余小字说明并修复遮挡。
- **4×2 桌面卡片挂件**：2×2 液态玻璃网格布局，左上「扫一扫」+ 3 个真实常用设备位（支持完整设备名、实时状态颜色标识与一键直达设备详情）。
- **4×1 桌面卡片挂件**：紧凑三栏布局，仅展示 3 个真实常用设备，实时同步名称与在线/运行中/蓝牙/离线状态。
- **NFC 贴一贴界面精简**：移除多余桌面卡片入口，贴近饮水机即可快速识别。
- **持久化同步**：挂件自动同步常用设备缓存（Android 本地 `MasterData` / iOS App Group `WidgetKit`），重启后也可直接展示真实设备。

## 下载安装

请前往本仓库 [Releases](../../releases/latest) 下载最新版本安装包：

### Android (`惠生活798 Pro.apk`)
- **应用名称**：`惠生活798 Pro`
- **包名**：`com.cloudora.water05`
- **版本**：`99.0.2` (`versionCode: 990002`)
- **最低系统**：Android 7.0 (API 24)
- **安装包大小**：`58,051,858` 字节（约 `55.36 MiB`）
- **APK SHA-256**：`814f421c564a3d3389bd31ad91097655614634718945b0f8cc3ee4b194855099`
- **签名证书 SHA-256**：`1e08a903aef9c3a721510b64ec764d01d3d094eb954161b62544ea8f187b5953`（Android Debug，v2/v3 签名）

### iOS (`惠生活798 Pro (iOS).ipa`)
- **应用名称**：`惠生活798 Pro`
- **Bundle ID**：`com.cloudora.water05`（小组件：`com.cloudora.water05.widget`）
- **版本**：`99.0.2` (`990002`)
- **最低系统**：iOS 16.0+（arm64 真机，原生 SwiftUI + WidgetKit）
- **安装方式**（未签名通用 `.ipa`，可通过以下任意方式签名安装）：
  - **TrollStore（巨魔商店，推荐）**：直接导入 `.ipa` 永久安装，支持桌面小组件与 NFC 能力。
  - **AltStore / SideStore / Sideloadly / 爱思助手 / 个人自签证书**：选择 `.ipa` 使用个人 Apple ID 或开发者证书重签安装（若使用免费个人 ID 签名，需在工具中自动替换 Bundle ID / App Group，或在设备详情页点击「在官方慧生活798打开」协同联动）。
  - **自动构建**：通过 `.github/workflows/build-ios.yml` 在 GitHub Actions `macos-latest` (Xcode) 云端自动构建产出。

## 仓库目录结构

```text
├── ios/
│   ├── project.yml               # XcodeGen 工程配置（主 App + WidgetKit 扩展）
│   ├── App/                      # 原生 SwiftUI 液态玻璃主应用（首页、扫码、NFC、登录、我的、设备控制）
│   ├── Widget/                   # WidgetKit 桌面小组件（4×2 扫一扫+3设备 / 4×1 3常用设备）
│   └── Shared/                   # App Group 共享挂件状态存储
├── .github/workflows/
│   └── build-ios.yml             # macOS Xcode 云端自动构建并发布 IPA 工作流
├── src/
│   ├── classes9/campus/water/    # Android LiquidGlass、WaterApp、WaterWidget(4×2)、WaterWidgetSmall(4×1) 等
│   └── classes10/campus/water/   # Android LoginFlow
├── res/                          # Android 液态玻璃与桌面挂件资源
├── patches/                      # Android Manifest 补丁与固化资源 ID
├── scripts/                      # Android DEX 构建脚本
└── SHA256SUMS.txt                # 发布包校验值
```
