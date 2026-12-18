import AppKit
import ApplicationServices

@main struct Monitor {
    @MainActor static func main() async {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.accessory)
        let check = CommandLine.arguments.contains("--check")
        func log(_ line: String) {
            print("[\(Date().formatted(date:.omitted,time:.standard))] \(line)")
            fflush(stdout)
        }
        guard AXIsProcessTrusted() else { log("缺少辅助功能权限"); exit(2) }
        let lock = open("SkyHello.lock", O_CREAT | O_RDWR, 0o600)
        if !check && (lock < 0 || flock(lock, LOCK_EX | LOCK_NB) != 0) {
            log("监控已运行，或无法创建锁文件"); exit(1)
        }
        if !check {
            ftruncate(lock,0)
            _ = String(getpid()).withCString { write(lock,$0,strlen($0)) }
        }
        var watcher = DesktopMessages()
        var owner: NSRunningApplication?
        var previous = ""
        func status(_ s: String) { if previous != s { log(s); previous = s } }
        func now() -> TimeInterval { ProcessInfo.processInfo.systemUptime }
        log(check ? "只读检查" : "Skydive Overlay · 仅新增屏幕文字标注触发，稳定 5 秒后发送一次")
        defer { watcher.stop() }
        repeat {
            if owner != nil { try? await Task.sleep(for:.milliseconds(180)) }
            let apps = NSRunningApplication.runningApplications(withBundleIdentifier:appID).filter {
                !$0.isTerminated && $0.executableURL?.lastPathComponent == "Skydive"
            }
            guard apps.count == 1, let app = apps.first else {
                status("等待唯一的 Skydive 主进程")
                if check { return }
                try? await Task.sleep(for:.milliseconds(300))
                continue
            }
            let pid = app.processIdentifier
            if owner?.processIdentifier != pid || owner?.isTerminated == true {
                watcher.stop()
                watcher = DesktopMessages()
                owner = app
            }
            watcher.diagnostic = { log($0) }
            watcher.poll(pid,now:now())
            if check {
                for _ in 0..<35 {
                    try? await Task.sleep(for:.milliseconds(100))
                    if watcher.online > 0 && watcher.online == watcher.count { break }
                }
            }
            let summary = "Skydive [\(pid)] · Overlay 已连接 \(watcher.online)/\(watcher.count) · 标注 \(watcher.gate.visible) · 待发送 \(watcher.gate.pending) \(watcher.failure)"
            if check {
                log(summary + " · " + (snapshot(pid)?.state ?? "等待输入框"))
                return
            }
            guard let id = watcher.gate.due(at:now()) else { status(summary); continue }
            guard !app.isHidden, let current = snapshot(pid) else {status(summary + " · 等待输入窗口");continue}
            guard current.ready, let field = current.input else {status(summary + " · " + current.state);continue}
            guard !app.isTerminated, watcher.gate.due(at:now()) == id else {continue}
            watcher.finish(id)
            let started = Date().timeIntervalSince1970
            let sent = deliverPrompt(field,pid:pid) { log("标注 #\(id) · " + $0) }
            guard sent != .skipped else { continue }
            log("标注 #\(id) · 已尝试提交 · " + (sent == .pressed ? "发送按钮" : sent == .returned ? "定向回车" : "按钮结果未知"))
            var owned = OwnedInsertion(field:field,pid:pid)
            var record: TimeInterval?
            for tick in 1...30 {
                try? await Task.sleep(for:.milliseconds(200))
                if app.isTerminated { break }
                owned.observe()
                if tick % 3 == 0 {
                    record = receiptTime(since:started)
                    if record != nil && !owned.unchanged { break }
                }
            }
            if let stamp = record {
                log("标注 #\(id) · Skydive 本地历史已记录 · \(Date(timeIntervalSince1970:stamp).formatted(date:.omitted,time:.standard))")
            } else {
                log("标注 #\(id) · 未查到接收记录，本次不重发")
            }
            if !app.isTerminated && owned.unchanged {
                log(owned.withdrawIfUnchanged()
                    ? "标注 #\(id) · 已清除程序本次遗留的原文，输入框可继续使用"
                    : "标注 #\(id) · 无法确认仍是程序写入的原文，保留输入框")
            }
        } while !check
    }
}
