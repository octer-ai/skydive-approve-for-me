import AppKit
import ApplicationServices

@main struct SkyApprove {
    @MainActor static func main() {
        guard AXIsProcessTrusted() else { print("缺少辅助功能权限"); exit(2) }
        let lock = open("SkyApprove.lock",O_RDWR | O_CREAT,0o600)
        guard lock >= 0, flock(lock,LOCK_EX | LOCK_NB) == 0 else {
            print("自动点击已运行或无法获取锁"); exit(1)
        }
        ftruncate(lock,0)
        _ = String(getpid()).withCString { write(lock,$0,strlen($0)) }
        let allowed = [
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex/skydive/Skydive.app").path,
            "/Applications/ChatGPT.app/Contents/Resources/Skydive.app"
        ]
        var state = ApproveAction()
        var previous = ""
        func log(_ s: String) {
            guard s != previous else { return }
            previous = s
            print("[\(Date().formatted(date:.omitted,time:.standard))] \(s)")
            fflush(stdout)
        }
        log("Skydive 自动点击 Approve 已开启")
        while true {
            autoreleasepool {
                let apps = NSRunningApplication.runningApplications(withBundleIdentifier:"com.openai.sky.dive")
                guard apps.count == 1, let app = apps.first, !app.isTerminated, !app.isHidden,
                      let path = app.bundleURL?.standardizedFileURL.path, allowed.contains(path) else {
                    log("等待唯一的可见 Skydive 应用")
                    return
                }
                let pid = app.processIdentifier
                log("Skydive [\(pid)] · " + state.tick(pid))
            }
            RunLoop.current.run(until:Date(timeIntervalSinceNow:0.45))
        }
    }
}
