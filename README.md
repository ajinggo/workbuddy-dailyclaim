<p align="center">
  <img src="./dailyclaim.svg" width="100%" alt="DailyClaim 界面示意图。每天 09:00 检查 WorkBuddy 加油站，可先检测卡片再开启自动领取。">
</p>

<p align="center">
  <a href="https://github.com/ajinggo/workbuddy-dailyclaim/releases/download/v1.0.0/DailyClaim-1.0.0.pkg"><strong>↓ 下载 macOS 安装包</strong></a>　 ·　 <a href="https://github.com/ajinggo/workbuddy-dailyclaim/releases/tag/v1.0.0">版本说明</a>　 ·　 <a href="./README.en.md">English</a>
</p>

# DailyClaim

每天早上 **09:00**，DailyClaim 会在你的 Mac 上打开 WorkBuddy，找到「Buddy加油站」后尝试领取 **100 积分**。早上没开电脑？当天登录后，它还会再检查。

适用于 macOS 13 及以上的 Apple Silicon 和 Intel Mac。上图为界面示意，实际外观随系统变化。

> [!IMPORTANT]
> v1.0.0 安装包未经 Apple 开发者证书签名或公证，系统可能拦截。可审阅[源码](./Sources/main.swift)后自行构建。卡片文案测试已通过，实际自动到账尚未验证。

## 第一次使用

1. **安装并登录**　[下载 DailyClaim](https://github.com/ajinggo/workbuddy-dailyclaim/releases/download/v1.0.0/DailyClaim-1.0.0.pkg)，双击安装。确认 WorkBuddy 位于「应用程序」内，已登录并展开左侧栏。如果装过 DailyClaim2，先暂停旧版、取消自启并退出。
2. **先试一次**　打开 DailyClaim，点「授权辅助功能」，在「系统设置 → 隐私与安全性 → 辅助功能」中允许 DailyClaim。等积分卡片出现后，点「仅检测卡片，不点击」。这一步不会领取积分。
3. **开启自动领取**　确认识别成功后，点「开启每日 09:00 领取及登录自启」。关闭窗口后程序继续运行，点菜单栏的「领分」可查看状态或暂停。

## 每天早上会发生什么？

| 时间 | DailyClaim 的操作 |
| :-- | :-- |
| 09:00 起 | 按 Mac 本地时间打开 WorkBuddy，等待左下角的轮播卡片，可能切换到前台。 |
| 等待约 70 秒 | 只匹配同时出现「Buddy加油站」「每日可领 100 积分」和唯一「立即领取」按钮的卡片。跳过邀请和购买活动。 |
| 没找到卡片 | 两轮检查的开始时间至少相隔 5 分钟，每天最多自动检查 3 轮。 |
| 找到卡片 | 点击前再核对一次。每个 Mac 用户每天最多自动尝试点击一次。请在 WorkBuddy 积分明细中确认到账。 |

## 常见问题

<details>
<summary><strong>需要一直开着电脑吗？</strong></summary>

不用。休眠期间不会唤醒 Mac。当天 09:00 后登录或唤醒时，如果程序在运行且仍有检查次数，就会补查。锁屏、离线或彻底退出程序可能影响领取。

</details>

<details>
<summary><strong>为什么提示未识别，或已请求领取却没看到积分？</strong></summary>

先查当天的积分明细。若仍可领取，请检查辅助功能权限，展开 WorkBuddy 左侧栏，确认卡片可见。客户端改版或文案变化也会影响识别。「已请求领取」只说明系统接受了点击请求。当天尝试点击后，即使报错也不会自动再点，可手动核实并领取。

</details>

<details>
<summary><strong>会读取密码或上传屏幕吗？</strong></summary>

DailyClaim 通过 macOS 辅助功能读取 WorkBuddy 界面并操作按钮。它无需录屏或输入密码，没有独立网络请求。开关、检查时间、次数和状态保存在本机。辅助功能权限可控制其他应用，请只授权可信构建。

</details>

<details>
<summary><strong>如何停用或卸载？</strong></summary>

选择「暂停并取消自启」后退出。要卸载，请将 DailyClaim 移至废纸篓，并在系统设置中撤销辅助功能权限。

</details>

## 从源码构建

安装 Xcode 和 macOS SDK，在项目根目录运行以下命令。

```sh
bash build.sh
open build/DailyClaim.app
```

[构建脚本](./build.sh)会编译两种架构、执行本地签名和文案测试，生成 `build/DailyClaim-1.0.0.pkg`。测试无需登录，不会实际领取。

[MIT 许可证](./LICENSE) · 独立开源项目，与 WorkBuddy 官方无关联。使用前请确认账户适用的活动规则允许自动操作。
