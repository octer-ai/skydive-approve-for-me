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
        guard AXIsProcessTrusted() else { log("Accessibility permission required"); exit(2) }
        let lock = open("SkyHello.lock", O_CREAT | O_RDWR, 0o600)
        if !check && (lock < 0 || flock(lock, LOCK_EX | LOCK_NB) != 0) {
            log("Overlay monitor already running or lock unavailable"); exit(1)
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
        log(check ? "Read-only check" : "Skydive overlay · One reply per new label after five seconds of stable text")
        defer { watcher.stop() }
        repeat {
            if owner != nil { try? await Task.sleep(for:.milliseconds(180)) }
            let apps = NSRunningApplication.runningApplications(withBundleIdentifier:appID).filter {
                !$0.isTerminated && $0.executableURL?.lastPathComponent == "Skydive"
            }
            guard apps.count == 1, let app = apps.first else {
                status("Waiting for a single Skydive process")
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
            let summary = "Skydive [\(pid)] · Overlays connected \(watcher.online)/\(watcher.count) · Labels \(watcher.gate.visible) · Pending \(watcher.gate.pending) \(watcher.failure)"
            if check {
                log(summary + " · " + (snapshot(pid)?.state ?? "Waiting for input field"))
                return
            }
            guard let id = watcher.gate.due(at:now()) else { status(summary); continue }
            guard !app.isHidden, let current = snapshot(pid) else {status(summary + " · Waiting for input window");continue}
            guard current.ready, let field = current.input else {status(summary + " · " + current.state);continue}
            guard !app.isTerminated, watcher.gate.due(at:now()) == id else {continue}
            watcher.finish(id)
            let started = Date().timeIntervalSince1970
            let sent = deliverPrompt(field,pid:pid) { log("Label #\(id) · " + $0) }
            guard sent != .skipped else { continue }
            log("Label #\(id) · Submission attempted · " + (sent == .pressed ? "Send button" : sent == .returned ? "Targeted Return key" : "Button action unconfirmed"))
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
                log("Label #\(id) · Found in Skydive history · \(Date(timeIntervalSince1970:stamp).formatted(date:.omitted,time:.standard))")
            } else {
                log("Label #\(id) · No receipt found. Skipping retries.")
            }
            if !app.isTerminated && owned.unchanged {
                log(owned.withdrawIfUnchanged()
                    ? "Label #\(id) · Removed the unchanged prompt. Input field ready."
                    : "Label #\(id) · Could not verify the original prompt. Leaving input untouched.")
            }
        } while !check
    }
}
