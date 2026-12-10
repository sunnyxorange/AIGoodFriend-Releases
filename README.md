# AIGoodFriend Releases

Official public binary distribution channel for **AIGoodFriend Workstation & Cross-Platform Fleet Agent**.
This repository hosts compiled installers and portable packages only (no server or proprietary source code).

## Latest Release (`client-v1.6.0`) Direct Downloads

Release Page: https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/tag/client-v1.6.0

> **What's New in `v1.6.0`**
> - **Unified Versioning**: Every installer, portable archive, UI header, and `agf --version` displays `v1.6.0`.
> - **Smart `< 20 KB` Online Bootstrapper**: `AIGoodFriend-WebSetup-x64-v1.6.0.exe` (17.0 KiB) auto-probes local proxy ports, supports direct & system proxy fallback, verifies SHA-256, and consumes filename-embedded tokens (`[AGFP-...]`, `[AGF1...]`, `[AGFL1...]`).
> - **Slimmer Offline Installers (~44% Smaller on Windows)**: Unbundles the 42 MiB `sing-box` binary and unused Chromium graphics/locale bloat (`AIGoodFriend-Setup-x64-v1.6.0.exe` reduced from 184.20 MiB to 102.98 MiB). Defaults to the built-in zero-binary Node dual-hop tunnel (with domestic CN CIDR direct routing), while supporting on-demand verified `sing-box` installation via UI or `agf engine install-singbox`.
> - **Dual-Mode Activation**: Supports both **Cloud Token (`AGF1.`)** and **Zero-Cloud Offline Direct Token (`AGFL1.`)** + manual SOCKS5 with automatic cloud-outage failover.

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
# Check installed version:
agf --version

# Activate Dual-Mode token (AGFL1 offline / AGF1 cloud / AGFP fleet pairing) and register OS daemon:
agf bootstrap <AGFL1...|AGF1...|AGFP-...> [--cloud-url https://your-cloud-endpoint]

# Check tunnel engine status or install optional sing-box TUN engine on demand:
agf engine status
agf engine install-singbox

# Check daemon service status:
agf service status
```
