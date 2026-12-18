<p align="left">
  <img src="docs/logo.svg" width="64" height="64" alt="AIGoodFriend Logo" />
</p>

# AIGoodFriend Releases

Official public binary distribution channel for **AIGoodFriend Workstation & Cross-Platform Fleet Agent**.
This repository hosts compiled installers and portable packages only (zero proprietary or server source code).

## Release flow (two-step)

1. **Assemble** (`.github/workflows/assemble-release.yml`): builds/uploads platform assets for a `client-v*` tag. By default `promote_latest=false`, so the GitHub Release stays a **pre-release** and the download portal/manifest are **not** updated.
2. **Promote** (`.github/workflows/promote-release.yml`): verifies the release is fully assembled (`latest.json` + `agf-bundle-*.zip` present), then marks it `--latest` (non-prerelease) and updates `docs/releases-manifest.json` / `docs/index.html`. Client OTA follows the Latest release, so promotion is the actual rollout.

For a gated rollout, run Assemble with `promote_latest=false` (default), validate the pre-release, then run Promote when ready. Setting `promote_latest=true` on Assemble keeps the legacy one-step behavior.

## Pure Branded Download Portal (Recommended)

**Direct Web Portal (No GitHub UI clutter)**: https://sunnyxorange.github.io/AIGoodFriend-Releases/

> [!NOTE]
> All Release tags (`client-v*`) target the isolated `binaries-only` branch containing **only a single `NOTICE.txt` file**. GitHub's platform-mandated `Source code (zip)` / `(tar.gz)` links contain zero application code.

## Latest Release (`client-v1.6.1`) Direct Downloads

Release Page: https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/tag/client-v1.6.1

| Platform | Package | Size | Download |
| --- | --- | --- | --- |
| Windows x64 (Smart Online WebSetup / 极速在线安装器) | `AIGoodFriend-WebSetup-x64-v1.6.1.exe` | 69.5 KiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-WebSetup-x64-v1.6.1.exe) |
| Windows x64 (Offline Installer / 离线完整版) | `AIGoodFriend-Setup-x64-v1.6.1.exe` | 103.10 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-Setup-x64-v1.6.1.exe) |
| Windows x64 (Portable / 绿色免安装版) | `AIGoodFriend-Windows-x64-v1.6.1.zip` | 103.04 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-Windows-x64-v1.6.1.zip) |
| macOS Apple Silicon (DMG) | `AIGoodFriend-macOS-arm64-v1.6.1.dmg` | 100.69 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-macOS-arm64-v1.6.1.dmg) |
| macOS Apple Silicon (ZIP) | `AIGoodFriend-macOS-arm64-v1.6.1.zip` | 97.27 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-macOS-arm64-v1.6.1.zip) |
| macOS Intel x64 (DMG) | `AIGoodFriend-macOS-x64-v1.6.1.dmg` | 104.90 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-macOS-x64-v1.6.1.dmg) |
| macOS Intel x64 (ZIP) | `AIGoodFriend-macOS-x64-v1.6.1.zip` | 101.47 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-macOS-x64-v1.6.1.zip) |
| Linux x64 (AppImage) | `AIGoodFriend-Linux-x86_64-v1.6.1.AppImage` | 97.50 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-Linux-x86_64-v1.6.1.AppImage) |
| Linux amd64 (Debian / Ubuntu) | `AIGoodFriend-Linux-amd64-v1.6.1.deb` | 67.99 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-Linux-amd64-v1.6.1.deb) |
| Linux x64 (`tar.gz`) | `AIGoodFriend-Linux-x64-v1.6.1.tar.gz` | 92.64 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-Linux-x64-v1.6.1.tar.gz) |
| Linux arm64 (`tar.gz`) | `AIGoodFriend-Linux-arm64-v1.6.1.tar.gz` | 92.63 MiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-Linux-arm64-v1.6.1.tar.gz) |
| Headless Cross-Platform CLI | `AIGoodFriend-CLI-Portable-v1.6.1.zip` | 132.7 KiB | [Download](https://github.com/sunnyxorange/AIGoodFriend-Releases/releases/download/client-v1.6.1/AIGoodFriend-CLI-Portable-v1.6.1.zip) |

## Quick Start (Headless CLI)

```bash
agf --version
agf bootstrap <AGFL1...|AGF1...|AGFP-...> [--cloud-url https://your-cloud-endpoint]
agf engine status
agf engine install-singbox
```
