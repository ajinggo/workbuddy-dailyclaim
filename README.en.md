# DailyClaim for Mac

<img src="./dailyclaim.svg" width="100%" alt="DailyClaim · macOS UI preview / 界面示意图">

<p align="center"><a href="https://github.com/ajinggo/workbuddy-dailyclaim/releases/download/v1.1.0/DailyClaim-1.1.0.pkg"><img src="./download.svg" width="272" alt="Download DailyClaim v1.1.0 for Mac · 下载 macOS 安装包"></a></p>

<p align="center">macOS 13+ · Apple Silicon &amp; Intel · 1.12 MB · MIT<br><a href="https://github.com/ajinggo/workbuddy-dailyclaim/releases/tag/v1.1.0">Release notes</a> · <a href="./README.md">简体中文</a> · <a href="https://github.com/ajinggo/workbuddy-dailyclaim/issues/new">Report an issue</a></p>

The **100-point** card rotates out of view while you work. DailyClaim watches for it at **9 AM local time** and tries to claim it for you. If your Mac is asleep, it can check later that day.

**Try it without clicking.** Use the detection button to see whether DailyClaim recognizes the offer. It works locally through macOS Accessibility, with no separate login or screen recording.

> [!IMPORTANT]
> The package lacks an Apple Developer ID signature and notarization. macOS may block it. You can review the source and build locally. Text matching has been tested. Successful automatic crediting has yet to be verified.

## Get started

1. Install the package. If you use DailyClaim2, disable its login item and quit it first. Sign in to WorkBuddy installed at `/Applications/WorkBuddy.app` and expand the sidebar.
2. Open DailyClaim and click **授权辅助功能**. Enable DailyClaim in System Settings → Privacy & Security → Accessibility. When the offer appears, click **仅检测卡片，不点击** to test recognition without claiming.
3. Click **开启每日 09:00 领取及登录自启** to enable scheduling and launch at login. Close the window to keep running. Use **领分** in the menu bar to check the status.

## What to expect

The app looks for the Chinese labels **Buddy加油站**, **每日可领100积分** and a single **立即领取** button on the same card. It checks the button again before pressing it. It may bring WorkBuddy to the front.

Each scan takes up to about 70 seconds. The first three scans start at least five minutes apart. After that, DailyClaim checks hourly while WorkBuddy runs. Waking your Mac or relaunching WorkBuddy can trigger an earlier check after a five-minute minimum interval. Click **立即补领 100 积分** to check now, even before 9 AM. Manual and automatic checks share a limit of one click attempt per local user per day, even if the click fails. Check your points history to confirm credit. A locked screen, hidden sidebar, connection loss or changes to the interface may prevent a claim.

## Privacy and removal

DailyClaim reads WorkBuddy controls using macOS Accessibility. It stores preferences, timing, counts and status locally. It has no network client and requires no password or screen recording. Accessibility lets software control other apps, so grant it only to builds you trust.

To uninstall, select **暂停并取消自启**, quit, move the app to Trash and revoke Accessibility access.

## Build

With Xcode and the macOS SDK installed, run these commands from the repository root.

```sh
bash build.sh
open build/DailyClaim.app
```

The [build script](./build.sh) builds both architectures, applies an ad hoc signature, runs text matching and scheduling tests and produces `build/DailyClaim-1.1.0.pkg`. Tests do not claim points.

[MIT](./LICENSE) · Independent project unaffiliated with WorkBuddy. Check that your account's offer permits automation before enabling it.
