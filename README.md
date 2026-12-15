# 惠生活798 Pro

基于液态玻璃（Liquid Glass）风格重设计的校园饮水客户端优化版，提供清爽界面、完整 4×1 / 4×2 桌面挂件与实时常用设备同步。

## 主要特性

- **液态玻璃 UI（FlClash 风格）**：全局半透明玻璃卡片、悬浮胶囊底栏、边缘到边缘沉浸式状态栏/导航栏适配，精简页面冗余小字说明并修复多处遮挡。
- **4×2 桌面卡片挂件**：2×2 液态玻璃网格布局，左上「扫一扫」+ 3 个真实常用设备位（支持 2 行完整设备名、实时状态颜色标识与冷启动直达设备详情）。
- **4×1 桌面卡片挂件**：紧凑三栏布局，直达 3 个真实常用设备，实时同步名称与在线/运行中/蓝牙/离线状态。
- **NFC 贴一贴界面精简**：移除多余桌面卡片入口，贴近饮水机即可快速识别。
- **持久化同步**：挂件自动同步内存与本地 `MasterData` 常用设备缓存，重启桌面或覆盖安装后也可直接展示真实设备。

## 下载安装

请前往本仓库 [Releases](../../releases/latest) 下载最终版安装包：`惠生活798 Pro.apk`

- **应用名称**：`惠生活798 Pro`
- **包名**：`com.cloudora.water05`
- **版本**：`99.0.2` (`versionCode: 990002`)
- **最低系统**：Android 7.0 (API 24)
- **安装包大小**：`58,051,858` 字节（约 `55.36 MiB`）
- **APK SHA-256**：`814f421c564a3d3389bd31ad91097655614634718945b0f8cc3ee4b194855099`
- **签名证书 SHA-256**：`1e08a903aef9c3a721510b64ec764d01d3d094eb954161b62544ea8f187b5953`（Android Debug，v2/v3 签名）

## 仓库目录结构

```text
├── src/
│   ├── classes9/campus/water/    # LiquidGlass、WaterApp、WaterWidget(4×2)、WaterWidgetSmall(4×1)、Quick、Reader 等
│   └── classes10/campus/water/   # LoginFlow
├── res/
│   ├── drawable/                 # 液态玻璃与桌面挂件样式资源
│   ├── layout/                   # 页面与 4×1 / 4×2 桌面挂件布局
│   ├── values/                   # 应用名称与文案资源
│   └── xml/                      # AppWidget Provider 配置
├── patches/
│   ├── AndroidManifest.patch     # Manifest 变更补丁
│   └── public_widget_ids.xml     # 固化的挂件资源 ID 清单
├── scripts/
│   ├── DexPatcher.java           # 基于 smali/dexlib2 的 DEX 合并工具
│   └── build_dex.py              # Java -> D8 -> Smali 合并构建脚本
└── SHA256SUMS.txt                # 发布包校验值
```
