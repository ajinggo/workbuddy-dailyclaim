# DailyClaim for macOS

[Download v1.0.0](https://github.com/ajinggo/workbuddy-dailyclaim/releases/download/v1.0.0/DailyClaim-1.0.0.pkg) · [Release notes](https://github.com/ajinggo/workbuddy-dailyclaim/releases/tag/v1.0.0) · [简体中文](./README.md)

At **9 AM local time**, DailyClaim opens WorkBuddy on your Mac and looks for the daily **100-point** offer. If your Mac is asleep, it can check later that day after you wake it. Supports macOS 13 or later on Intel and Apple Silicon.

> [!IMPORTANT]
> The package lacks an Apple Developer ID signature and notarization. macOS may block it. You can review the source and build locally. Text matching has been tested. Successful automatic crediting has yet to be verified.

## Get started

1. Install the package. If you use DailyClaim2, disable its login item and quit it first. Sign in to WorkBuddy installed at `/Applications/WorkBuddy.app` and expand the sidebar.
2. Open DailyClaim and click **授权辅助功能**. Enable DailyClaim in System Settings → Privacy & Security → Accessibility. When the offer appears, click **仅检测卡片，不点击** to test recognition without claiming.
3. Click **开启每日 09:00 领取及登录自启** to enable scheduling and launch at login. Close the window to keep running. Use **领分** in the menu bar to check the status.

## What to expect

The app looks for the Chinese labels **Buddy加油站**, **每日可领100积分** and a single **立即领取** button on the same card. It checks the button again before pressing it. It may bring WorkBuddy to the front.

Each scan takes up to about 70 seconds. Up to three automatic scans can start per day, at least five minutes apart. The app attempts at most one automatic click per local user per day, even if the click fails. Check your points history to confirm credit. A locked screen, hidden sidebar, connection loss or changes to the interface may prevent a claim.

## Privacy and removal

DailyClaim reads WorkBuddy controls using macOS Accessibility. It stores preferences, timing, counts and status locally. It has no network client and requires no password or screen recording. Accessibility lets software control other apps, so grant it only to builds you trust.

To uninstall, select **暂停并取消自启**, quit, move the app to Trash and revoke Accessibility access.

## Build

With Xcode and the macOS SDK installed, run these commands from the repository root.

```sh
bash build.sh
open build/DailyClaim.app
```

The [build script](./build.sh) builds both architectures, applies an ad hoc signature, runs text matching tests and produces `build/DailyClaim-1.0.0.pkg`. Tests do not claim points.

[MIT](./LICENSE) · Independent project unaffiliated with WorkBuddy. Check that your account's offer permits automation before enabling it.
