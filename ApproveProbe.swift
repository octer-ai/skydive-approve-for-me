import AppKit
import ApplicationServices

@main struct ApproveProbe {
    static func main() {
        let args = Array(CommandLine.arguments.dropFirst())
        let watch = args.contains("--watch")
        let filter = args.first { !$0.hasPrefix("--") }
        if args.contains("--help") || args.contains(where: { $0.hasPrefix("--") && $0 != "--watch" }) || args.filter({ !$0.hasPrefix("--") }).count > 1 {
            print("Usage: ApproveProbe [--watch] [app name or PID]\nScans once by default. Use --watch for continuous scanning. Press Control+C to stop.")
            exit(args.contains("--help") ? 0 : 1)
        }
        guard AXIsProcessTrusted() else {
            print("Allow the app that launched this tool (such as Terminal) in System Settings → Privacy & Security → Accessibility and try again.")
            exit(2)
        }
        let stamp = DateFormatter()
        stamp.dateFormat = "HH:mm:ss"
        var previous: [pid_t: String] = [:]
        var first = true
        print("Read-only Approve scan for \(filter ?? "all regular apps"). Clicks are disabled.")
        if watch { print("Watching for changes after the initial scan. Press Control+C to stop.") }
        repeat {
            autoreleasepool {
                var current: [pid_t: String] = [:]
                var count = 0
                for app in NSWorkspace.shared.runningApplications {
                    let pid = app.processIdentifier
                    let name = app.localizedName ?? app.bundleIdentifier ?? "Unknown app"
                    if let filter {
                        guard filter == String(pid) || filter.caseInsensitiveCompare(name) == .orderedSame || filter == app.bundleIdentifier else { continue }
                    } else if app.activationPolicy != .regular { continue }
                    let report = inspect(pid)
                    count += report.hits.count
                    let header = "\(name) [\(pid)]"
                    let details = report.hits.isEmpty ? "No matches" : report.hits.joined(separator: "\n    ")
                    let status = report.status.isEmpty ? "" : " · \(report.status)"
                    let signature = details + status
                    current[pid] = signature
                    if previous[pid] != signature {
                        print("[\(stamp.string(from: Date()))] \(header) · Buttons scanned \(report.buttons) · \(details)\(status)")
                    }
                }
                for pid in previous.keys where current[pid] == nil {
                    print("[\(stamp.string(from: Date()))] Process \(pid) left the scan.")
                }
                if first || previous != current {
                    print(current.isEmpty ? "No matching apps are running." : "Apps scanned \(current.count) · Approve matches \(count)")
                    fflush(stdout)
                }
                previous = current
                first = false
            }
            if watch { Thread.sleep(forTimeInterval: filter == nil ? 3 : 1) }
        } while watch
    }
}
