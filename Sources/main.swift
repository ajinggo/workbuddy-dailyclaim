import Cocoa
import ServiceManagement

func eligible(_ s: String) -> Bool {
  let t = s.filter { !$0.isWhitespace }
  return t.contains("Buddy加油站") && t.contains("每日可领100积分") && t.contains("立即领取")
    && !["邀请", "购买", "付费", "已领取", "充值", "兑换", "订阅", "消耗"].contains(where: t.contains)
}
func due(hour: Int, tries: Int, elapsed: Double, resumed: Bool, pressed: Bool) -> Bool {
  guard hour >= 9 && !pressed else { return false }
  return tries == 0 || elapsed >= ((tries < 3 || resumed) ? 300 : 3600)
}
if CommandLine.arguments.contains("--test") {
  let card = "Buddy加油站 每日可领 100 积分，有效期为领取之日起1个月 立即领取"
  precondition(eligible(card))
  for word in ["Buddy加油站", "每日可领", "立即领取", "100"] {
    precondition(!eligible(card.replacingOccurrences(of: word, with: "1100")))
  }
  precondition(!eligible(card + "已领取") && !eligible("邀好友赚积分 去邀请"))
  precondition(!due(hour: 8, tries: 0, elapsed: 9999, resumed: true, pressed: false))
  precondition(due(hour: 12, tries: 0, elapsed: 0, resumed: false, pressed: false))
  precondition(due(hour: 9, tries: 1, elapsed: 300, resumed: false, pressed: false))
  precondition(!due(hour: 9, tries: 3, elapsed: 301, resumed: false, pressed: false))
  precondition(due(hour: 10, tries: 3, elapsed: 3600, resumed: false, pressed: false))
  precondition(due(hour: 23, tries: 8, elapsed: 350, resumed: true, pressed: false))
  precondition(!due(hour: 23, tries: 8, elapsed: 6000, resumed: true, pressed: true))
  print("OK")
  exit(0)
}
typealias E = AXUIElement
func attr(_ e: E, _ k: String) -> AnyObject? {
  var v: CFTypeRef?
  AXUIElementCopyAttributeValue(e, k as CFString, &v)
  return v
}
func rect(_ e: E) -> CGRect? {
  var r = CGRect.zero
  guard let p = attr(e, "AXPosition"), let s = attr(e, "AXSize"),
    CFGetTypeID(p) == AXValueGetTypeID(), CFGetTypeID(s) == AXValueGetTypeID(),
    AXValueGetValue(p as! AXValue, .cgPoint, &r.origin),
    AXValueGetValue(s as! AXValue, .cgSize, &r.size)
  else { return nil }
  return r
}
func find(_ root: E) -> E? {
  guard let w = (attr(root, "AXWindows") as? [E])?.first, let frame = rect(w) else { return nil }
  var count = 0
  var hits = [E]()
  func scan(_ e: E, _ depth: Int) -> [String] {
    count += 1
    if depth > 42 || count > 3000 { return [] }
    let box = rect(e)
    if let b = box, b.width > 0, b.height > 0,
      b.minX > frame.minX + frame.width * 0.48 || b.maxY < frame.midY
    {
      return []
    }
    var words = ["AXTitle", "AXDescription", "AXValue"].compactMap { attr(e, $0) as? String }
    let start = hits.count
    for c in attr(e, "AXChildren") as? [E] ?? [] { words += scan(c, depth + 1) }
    if attr(e, "AXRole") as? String == "AXButton", words.contains("立即领取"),
      attr(e, "AXEnabled") as? Bool == true, let b = box, frame.contains(b), b.midY > frame.midY,
      b.midX < frame.minX + frame.width * 0.46
    {
      hits.append(e)
    }
    if hits.count == start + 1, let b = box, b.width <= 460, b.height <= 280, b.height > 55,
      b.minY >= frame.midY, b.minX < frame.minX + 80, let button = rect(hits[start]),
      b.contains(button), button.midX > b.midX, button.midY > b.midY,
      eligible(words.joined(separator: " "))
    {
      found = hits[start]
    }
    return words
  }
  var found: E?
  _ = scan(w, 0)
  return hits.count == 1 && count <= 3000 ? found : nil
}
let app = NSApplication.shared
let prefs = UserDefaults.standard
class Controller: NSObject, NSApplicationDelegate {
  let panel = NSWindow(
    contentRect: NSRect(x: 0, y: 0, width: 460, height: 382),
    styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
  let info = NSTextField(labelWithString: "")
  @objc func showPanel() {
    panel.makeKeyAndOrderFront(nil)
    app.activate(ignoringOtherApps: true)
  }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    showPanel()
    return true
  }
  func applicationDidFinishLaunching(_ notification: Notification) { start() }

  let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
  let menu = NSMenu(), status = NSMenuItem()
  var remaining = 0, dry = true, root: E?
  func add(_ title: String, _ action: Selector) {
    let i = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
    i.target = self
  }
  var resumed = false
  var started = Date()
  @objc func wake(_ note: Notification) {
    if note.name == NSWorkspace.didLaunchApplicationNotification {
      guard
        (note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?
          .bundleIdentifier == "com.tencent.workbuddy.mac", remaining == 0
      else { return }
    }
    resumed = true
  }
  @objc func claimNow() {
    guard remaining == 0 else {
      msg("正在检查，请等待当前轮次结束")
      return
    }
    if let old = prefs.object(forKey: "pressed") as? Date, Calendar.current.isDateInToday(old) {
      msg("今天已尝试点击，请查看积分明细")
      return
    }
    begin(false)
  }
  func start() {
    let nc = NSWorkspace.shared.notificationCenter
    for name in [
      NSWorkspace.didWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification,
      NSWorkspace.didLaunchApplicationNotification,
    ] {
      nc.addObserver(self, selector: #selector(wake(_:)), name: name, object: nil)
    }
    item.button?.title = "领分"
    item.menu = menu
    menu.addItem(status)
    status.title = prefs.string(forKey: "msg") ?? "等待检测"
    panel.title = "DailyClaim · WorkBuddy"
    panel.isReleasedWhenClosed = false
    panel.center()
    let title = NSTextField(labelWithString: "Buddy 加油站")
    title.font = .boldSystemFont(ofSize: 23)
    let subtitle = NSTextField(labelWithString: "每日 09:00   ·   100 积分   ·   关闭窗口后继续运行")
    subtitle.textColor = .secondaryLabelColor
    info.stringValue = status.title
    info.textColor = .systemTeal
    let stack = NSStackView(views: [title, subtitle, info])
    stack.orientation = .vertical
    stack.spacing = 12
    for (name, action) in [
      ("授权辅助功能", #selector(permission)), ("仅检测卡片，不点击", #selector(check)),
      ("立即补领 100 积分", #selector(claimNow)), ("开启每日 09:00 领取及登录自启", #selector(enable)),
      ("暂停并取消自启", #selector(disable)),
    ] {
      let button = NSButton(title: name, target: self, action: action)
      button.widthAnchor.constraint(equalToConstant: 300).isActive = true
      stack.addArrangedSubview(button)
    }
    panel.contentView!.addSubview(stack)
    stack.translatesAutoresizingMaskIntoConstraints = false
    stack.centerXAnchor.constraint(equalTo: panel.contentView!.centerXAnchor).isActive = true
    stack.centerYAnchor.constraint(equalTo: panel.contentView!.centerYAnchor).isActive = true
    if !prefs.bool(forKey: "on") { showPanel() }
    add("立即补领 100 积分", #selector(claimNow))
    add("打开设置", #selector(showPanel))
    add("授权辅助功能", #selector(permission))
    add("仅检测卡片", #selector(check))
    add("开启每日 09:00 并登录自启", #selector(enable))
    add("暂停并取消自启", #selector(disable))
    add("退出", #selector(stop))
    Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in self.tick() }
  }
  func msg(_ s: String) {
    info.stringValue = s
    status.title = s
    prefs.set(s, forKey: "msg")
  }
  @objc func permission() {
    _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
  }
  @objc func check() { if remaining == 0 { begin(true) } }
  @objc func enable() {
    guard AXIsProcessTrusted() else {
      permission()
      return
    }
    do {
      if SMAppService.mainApp.status != .enabled { try SMAppService.mainApp.register() }
      prefs.set(true, forKey: "on")
      msg(SMAppService.mainApp.status == .enabled ? "已开启 09:00，今天过点会补查" : "请在登录项允许自启")
    } catch { msg("自启注册失败，请移至应用程序后重试") }
  }
  @objc func disable() {
    remaining = 0
    prefs.set(false, forKey: "on")
    try? SMAppService.mainApp.unregister()
    msg("已暂停")
  }
  @objc func stop() { app.terminate(nil) }
  func begin(_ test: Bool) {
    guard AXIsProcessTrusted() else {
      msg("请授权辅助功能")
      return
    }
    started = Date()
    dry = test
    remaining = 35
    root = nil
    msg("正在等待积分卡片")
    let config = NSWorkspace.OpenConfiguration()
    config.activates = test || !prefs.bool(forKey: "on") || prefs.integer(forKey: "tries") <= 1
    if !config.activates
      && !NSRunningApplication.runningApplications(
        withBundleIdentifier: "com.tencent.workbuddy.mac"
      ).isEmpty
    {
      return
    }
    NSWorkspace.shared.openApplication(
      at: URL(fileURLWithPath: "/Applications/WorkBuddy.app"), configuration: config
    ) { _, _ in }
  }
  func tick() {
    let date = Date()
    let cal = Calendar.current
    let day = cal.startOfDay(for: date)
    if remaining == 0 {
      guard prefs.bool(forKey: "on"), cal.component(.hour, from: date) >= 9,
        prefs.object(forKey: "pressed") as? Date != day, AXIsProcessTrusted()
      else { return }
      if prefs.object(forKey: "day") as? Date != day {
        prefs.set(day, forKey: "day")
        prefs.set(0, forKey: "tries")
      }
      let tries = prefs.integer(forKey: "tries")
      guard
        due(
          hour: cal.component(.hour, from: date), tries: tries,
          elapsed: date.timeIntervalSince1970 - prefs.double(forKey: "last"), resumed: resumed,
          pressed: false)
      else { return }
      if tries >= 3
        && NSRunningApplication.runningApplications(
          withBundleIdentifier: "com.tencent.workbuddy.mac"
        ).isEmpty
      {
        if status.title != "等待 WorkBuddy 打开，或点立即补领" { msg("等待 WorkBuddy 打开，或点立即补领") }
        return
      }
      resumed = false
      prefs.set(date.timeIntervalSince1970, forKey: "last")
      prefs.set(prefs.integer(forKey: "tries") + 1, forKey: "tries")
      begin(false)
      return
    }
    if !cal.isDate(started, inSameDayAs: date) {
      remaining = 0
      msg("已跨天，等待下一轮")
      return
    }
    remaining -= 1
    if remaining == 0 {
      msg(dry || !prefs.bool(forKey: "on") ? "未找到卡片，未点击" : "未找到卡片，稍后补查，也可立即补领")
      return
    }
    guard
      let a = NSRunningApplication.runningApplications(
        withBundleIdentifier: "com.tencent.workbuddy.mac"
      ).first
    else { return }
    if root == nil {
      root = AXUIElementCreateApplication(a.processIdentifier)
      AXUIElementSetAttributeValue(root!, "AXManualAccessibility" as CFString, kCFBooleanTrue)
      return
    }
    guard let r = root, let b = find(r) else { return }
    remaining = 0
    if dry {
      showPanel()
      msg("已识别 100 积分，未点击")
      return
    }
    guard let again = find(r), CFEqual(b, again) else {
      msg("卡片已变化，未点击")
      return
    }
    guard cal.isDate(started, inSameDayAs: Date()), prefs.object(forKey: "pressed") as? Date != day
    else { return }
    prefs.set(day, forKey: "pressed")
    msg(
      AXUIElementPerformAction(b, "AXPress" as CFString) == .success ? "已请求领取，到账待核实" : "点击失败，请手动核实")
  }
}
let controller = Controller()
app.delegate = controller
app.setActivationPolicy(.regular)
app.run()
