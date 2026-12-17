# 玄音台 XUANYIN

**听得见的文化 · Culture you can hear**

A native iOS music & video app for traditional Chinese culture — Taoist chant, Buddhist sutras, folk instruments and Zi Ping astrology — built with SwiftUI and styled after YouTube Music.

原生 iOS 音乐 / 视频应用，专注中国传统文化内容（道乐、梵呗、民乐、八字命理），使用 SwiftUI 构建，界面参考 YouTube Music。

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home">
  <img src="docs/screenshots/explore.png" width="200" alt="Explore">
  <img src="docs/screenshots/library.png" width="200" alt="Library">
  <img src="docs/screenshots/search.png" width="200" alt="Search">
  <img src="docs/screenshots/settings.png" width="200" alt="Settings">
</p>

## 下载 / Download

| 平台 / Platform | 安装包 / Installer | 说明 / Notes |
|---|---|---|
| **iOS** | [XUANYIN-1.3-ios.ipa](https://github.com/Leechuihui/xuanyin/releases/download/v1.3/XUANYIN-1.3-ios.ipa) | 原生 SwiftUI 应用，需侧载 / Native SwiftUI app, sideload required |
| **Android** | [XUANYIN-1.3-android.apk](https://github.com/Leechuihui/xuanyin/releases/download/v1.3/XUANYIN-1.3-android.apk) | 原生 Kotlin + Compose，直接安装 / Native Kotlin + Compose, install directly |

全部版本见 [Releases](https://github.com/Leechuihui/xuanyin/releases)。See all builds in [Releases](https://github.com/Leechuihui/xuanyin/releases).

**iOS 安装 / iOS install** — 使用 [AltStore](https://altstore.io/) 或 [Sideloadly](https://sideloadly.io/) 侧载，然后在「设置 → 通用 → VPN与设备管理」中信任证书。个人证书有效期 7 天。
Sideload with [AltStore](https://altstore.io/) or [Sideloadly](https://sideloadly.io/), then trust the certificate in **Settings → General → VPN & Device Management**. Personal certificates expire after 7 days.

**Android 安装 / Android install** — 直接下载 APK 安装，首次需允许「安装未知来源应用」。
Download the APK and install it directly; allow "install from unknown sources" when prompted.

---

## English

### Features

- **YouTube Music–style UI** — pure-black canvas, pill chips, horizontal shelves, mini player docked above the tab bar, full-screen now-playing sheet.
- **Native playback** — `AVPlayer` + `AVAudioSession(.playback)`, so audio keeps playing in the background and on the lock screen.
- **Now Playing & remote control** — lock screen, Control Center, AirPods and CarPlay transport controls via `MPNowPlayingInfoCenter` / `MPRemoteCommandCenter`.
- **Dynamic Island** — Live Activity with a rotating bagua seal and a violet waveform that reacts to playback state.
- **Six languages** — 简体中文, English, Español, Русский, 日本語, Français. Follows the system language on first launch and can be overridden in Settings.
- **Local library** — favourites, watch history and channel subscriptions are stored on-device with `UserDefaults`; no account server required.
- **Collapsible shelves** — every home shelf expands from a horizontal strip into a two-column grid.
- **Timeline & queue** — scrubber with elapsed/remaining time, up-next preview and a collapsible queue list.

### Requirements

| | |
|---|---|
| Xcode | 15.0 or newer |
| iOS deployment target | 15.0 |
| Swift | 5.9 |
| Device | iPhone with iOS 16.1+ for Dynamic Island |

### Build

```bash
git clone https://github.com/Leechuihui/xuanyin.git
cd xuanyin/ios/App
pod install
open App.xcworkspace
```

Select your development team under **Signing & Capabilities**, then run on a simulator or device.

Command line:

```bash
./build.sh ios
./build.sh android
```

### Project layout

```
ios/App/App/Native/
├── XuanYinApp.swift
├── RootView.swift
├── HomeView.swift
├── ExploreView.swift
├── LibraryView.swift
├── SearchView.swift
├── PlayerView.swift
├── QueueSheet.swift
├── LyricsSheet.swift
├── CommentsSheet.swift
├── AccountView.swift
├── SettingsView.swift
├── MiniPlayer.swift
├── PlayerEngine.swift
├── LiveActivityBridge.swift
├── VideoSurface.swift
├── APIClient.swift
├── Models.swift
├── Localization.swift
├── Theme.swift
└── content.json
```

### Content

`content.json` ships a catalogue of 105 tracks across 13 channels and 16 playlists. Each entry links to its public YouTube source; the app does not bundle or redistribute any media.

### Licence

Source code is released under the MIT Licence. Catalogue metadata and artwork belong to their respective owners.

---

## 中文

### 功能

- **YouTube Music 风格界面** — 纯黑画布、胶囊筛选、横向货架、贴底迷你播放器、全屏播放页。
- **原生播放** — `AVPlayer` + `AVAudioSession(.playback)`，回到主界面或锁屏后音乐继续播放。
- **锁屏与遥控** — 通过 `MPNowPlayingInfoCenter` / `MPRemoteCommandCenter` 支持锁屏、控制中心、AirPods 与车机控制。
- **灵动岛** — Live Activity 显示旋转八卦印章与紫色律动波形。
- **六种语言** — 简体中文、English、Español、Русский、日本語、Français。首次启动跟随系统语言，可在设置中手动切换。
- **本地音乐库** — 收藏、观看历史、频道订阅保存在本机 `UserDefaults`，无需账号服务器。
- **货架可折叠** — 首页每个货架可从横向滑动条展开为两列网格。
- **时间线与播放列表** — 进度条显示已播放/剩余时间，含下一首预览与可折叠曲单。

### 环境要求

| | |
|---|---|
| Xcode | 15.0 或更高 |
| iOS 最低版本 | 15.0 |
| Swift | 5.9 |
| 设备 | 灵动岛需 iOS 16.1+ 的 iPhone |

### 构建

```bash
git clone https://github.com/Leechuihui/xuanyin.git
cd xuanyin/ios/App
pod install
open App.xcworkspace
```

在 **Signing & Capabilities** 中选择你的开发者团队，然后在模拟器或真机上运行。

命令行构建：

```bash
./build.sh ios
./build.sh android
```

### 目录结构

```
ios/App/App/Native/
├── XuanYinApp.swift
├── RootView.swift
├── HomeView.swift
├── ExploreView.swift
├── LibraryView.swift
├── SearchView.swift
├── PlayerView.swift
├── QueueSheet.swift
├── LyricsSheet.swift
├── CommentsSheet.swift
├── AccountView.swift
├── SettingsView.swift
├── MiniPlayer.swift
├── PlayerEngine.swift
├── LiveActivityBridge.swift
├── VideoSurface.swift
├── APIClient.swift
├── Models.swift
├── Localization.swift
├── Theme.swift
└── content.json
```

### 内容说明

`content.json` 内置 105 条曲目、13 个频道、16 个播放列表。每条记录链接到其公开的 YouTube 来源，应用本身不打包或再分发任何媒体文件。

### 许可 / License

源代码以 MIT 许可发布，**作者与版权归 Leechuihui 一人所有**（原创作品，非 fork）。内容元数据与封面版权归各自所有者所有。

Source code is released under the MIT License. **Sole author & copyright: Leechuihui** — this is an original work, not a fork. Content metadata and artwork remain with their respective owners.

---

## Author

**Leechuihui** — sole author / 唯一作者 · [github.com/Leechuihui](https://github.com/Leechuihui) · [github.com/Leechuihui/xuanyin](https://github.com/Leechuihui/xuanyin)
