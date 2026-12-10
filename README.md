# AIGoodFriend Releases

Official public binary distribution channel for **AIGoodFriend Workstation & Cross-Platform Fleet Agent**.
This repository hosts compiled installers and portable packages only (zero proprietary or server source code).

## Pure Branded Download Portal (Recommended)

**Direct Web Portal (No GitHub UI clutter)**: https://sunnyxorange.github.io/AIGoodFriend-Releases/

> [!NOTE]
> All Release tags (`client-v*`) target the isolated `binaries-only` branch containing **only a single `NOTICE.txt` file**. GitHub's platform-mandated `Source code (zip)` / `(tar.gz)` links contain zero application code.

## Latest Release (`client-v1.6.0`) Direct Downloads

Release Page: https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/tag/client-v1.6.0

| Platform | Package | Size | Download |
| --- | --- | --- | --- |
| Windows x64 (Smart Online WebSetup / 极速在线安装器) | `AIGoodFriend-WebSetup-x64-v1.6.0.exe` | 17.0 KiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-WebSetup-x64-v1.6.0.exe) |
| Windows x64 (Offline Installer / 离线完整版) | `AIGoodFriend-Setup-x64-v1.6.0.exe` | 102.98 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-Setup-x64-v1.6.0.exe) |
| Windows x64 (Portable / 绿色免安装版) | `AIGoodFriend-Windows-x64-v1.6.0.zip` | 102.97 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-Windows-x64-v1.6.0.zip) |
| macOS Apple Silicon (DMG) | `AIGoodFriend-macOS-arm64-v1.6.0.dmg` | 100.64 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-macOS-arm64-v1.6.0.dmg) |
| macOS Apple Silicon (ZIP) | `AIGoodFriend-macOS-arm64-v1.6.0.zip` | 97.34 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-macOS-arm64-v1.6.0.zip) |
| macOS Intel x64 (DMG) | `AIGoodFriend-macOS-x64-v1.6.0.dmg` | 104.85 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-macOS-x64-v1.6.0.dmg) |
| macOS Intel x64 (ZIP) | `AIGoodFriend-macOS-x64-v1.6.0.zip` | 101.54 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-macOS-x64-v1.6.0.zip) |
| Linux x64 (AppImage) | `AIGoodFriend-Linux-x86_64-v1.6.0.AppImage` | 97.50 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-Linux-x86_64-v1.6.0.AppImage) |
| Linux amd64 (Debian / Ubuntu) | `AIGoodFriend-Linux-amd64-v1.6.0.deb` | 67.80 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-Linux-amd64-v1.6.0.deb) |
| Linux x64 (`tar.gz`) | `AIGoodFriend-Linux-x64-v1.6.0.tar.gz` | 92.57 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-Linux-x64-v1.6.0.tar.gz) |
| Linux arm64 (`tar.gz`) | `AIGoodFriend-Linux-arm64-v1.6.0.tar.gz` | 92.57 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-Linux-arm64-v1.6.0.tar.gz) |
| Headless Cross-Platform CLI | `AIGoodFriend-CLI-Portable-v1.6.0.zip` | 132.7 KiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.0/AIGoodFriend-CLI-Portable-v1.6.0.zip) |

## Quick Start (Headless CLI)

```bash
agf --version
agf bootstrap <AGFL1...|AGF1...|AGFP-...> [--cloud-url https://your-cloud-endpoint]
agf engine status
agf engine install-singbox
```
