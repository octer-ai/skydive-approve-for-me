import AppKit
import ApplicationServices

@main struct ApproveProbe {
    static func main() {
        let args = Array(CommandLine.arguments.dropFirst())
        let watch = args.contains("--watch")
        let filter = args.first { !$0.hasPrefix("--") }
        if args.contains("--help") || args.contains(where: { $0.hasPrefix("--") && $0 != "--watch" }) || args.filter({ !$0.hasPrefix("--") }).count > 1 {
            print("用法：ApproveProbe [--watch] [应用名或进程号]\n默认扫描一次。--watch 持续检测，按 Control+C 结束。")
            exit(args.contains("--help") ? 0 : 1)
        }
        guard AXIsProcessTrusted() else {
            print("缺少辅助功能权限。请在「系统设置 → 隐私与安全性 → 辅助功能」中允许启动本程序的应用（例如终端），然后重试。")
            exit(2)
        }
        let stamp = DateFormatter()
        stamp.dateFormat = "HH:mm:ss"
        var previous: [pid_t: String] = [:]
        var first = true
        print("只读检测 Approve，范围：\(filter ?? "所有常规应用")。不会执行点击。")
        if watch { print("持续检测中，按 Control+C 停止。仅显示初次结果和后续变化。") }
        repeat {
            autoreleasepool {
                var current: [pid_t: String] = [:]
                var count = 0
                for app in NSWorkspace.shared.runningApplications {
                    let pid = app.processIdentifier
                    let name = app.localizedName ?? app.bundleIdentifier ?? "未知应用"
                    if let filter {
                        guard filter == String(pid) || filter.caseInsensitiveCompare(name) == .orderedSame || filter == app.bundleIdentifier else { continue }
                    } else if app.activationPolicy != .regular { continue }
                    let report = inspect(pid)
                    count += report.hits.count
                    let header = "\(name) [\(pid)]"
                    let details = report.hits.isEmpty ? "未检出" : report.hits.joined(separator: "\n    ")
                    let status = report.status.isEmpty ? "" : " · \(report.status)"
                    let signature = details + status
                    current[pid] = signature
                    if previous[pid] != signature {
                        print("[\(stamp.string(from: Date()))] \(header) · \(report.buttons) 个按钮 · \(details)\(status)")
                    }
                }
                for pid in previous.keys where current[pid] == nil {
                    print("[\(stamp.string(from: Date()))] 进程 \(pid) 已退出检测范围。")
                }
                if first || previous != current {
                    print(current.isEmpty ? "未找到匹配的运行中应用。" : "本轮检查 \(current.count) 个应用，检出 \(count) 个 Approve 按钮。")
                    fflush(stdout)
                }
                previous = current
                first = false
            }
            if watch { Thread.sleep(forTimeInterval: filter == nil ? 3 : 1) }
        } while watch
    }
}
