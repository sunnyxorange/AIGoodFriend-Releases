# AIGoodFriend Releases

Official public binary distribution channel for **AIGoodFriend Workstation & Cross-Platform Fleet Agent**.
This repository hosts compiled installers and portable packages only (no server or proprietary source code).

## Latest Release (`client-v1.5.0`) Direct Downloads

Release Page: https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/tag/client-v1.5.0

| Platform | Package | Download |
| --- | --- | --- |
| Windows x64 (Installer / 安装版) | `AIGoodFriend-Setup-x64.exe` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-Setup-x64.exe) |
| Windows x64 (Portable / 绿色版) | `AIGoodFriend-Windows-x64-Phase1.zip` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-Windows-x64-Phase1.zip) |
| macOS Apple Silicon (DMG) | `AIGoodFriend-macOS-arm64-1.5.0.dmg` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-macOS-arm64-1.5.0.dmg) |
| macOS Apple Silicon (ZIP) | `AIGoodFriend-macOS-arm64-1.5.0.zip` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-macOS-arm64-1.5.0.zip) |
| macOS Intel x64 (DMG) | `AIGoodFriend-macOS-x64-1.5.0.dmg` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-macOS-x64-1.5.0.dmg) |
| macOS Intel x64 (ZIP) | `AIGoodFriend-macOS-x64-1.5.0.zip` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-macOS-x64-1.5.0.zip) |
| Linux x64 (AppImage) | `AIGoodFriend-Linux-x86_64-1.5.0.AppImage` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-Linux-x86_64-1.5.0.AppImage) |
| Linux amd64 (Debian / Ubuntu) | `AIGoodFriend-Linux-amd64-1.5.0.deb` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-Linux-amd64-1.5.0.deb) |
| Linux x64 (`tar.gz`) | `AIGoodFriend-Linux-x64-1.5.0.tar.gz` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-Linux-x64-1.5.0.tar.gz) |
| Linux arm64 (`tar.gz`) | `AIGoodFriend-Linux-arm64-1.5.0.tar.gz` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-Linux-arm64-1.5.0.tar.gz) |
| Headless Cross-Platform CLI | `AIGoodFriend-CLI-Portable.zip` | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.5.0/AIGoodFriend-CLI-Portable.zip) |

## Quick Start (Headless CLI)

```bash
# Activate delivery token or fleet pairing code, configure MCP/Skills, and register persistent OS daemon:
agf bootstrap <AGF1...|AGFP-...> [--cloud-url https://your-cloud-endpoint]

# Check service status:
agf service status
```
