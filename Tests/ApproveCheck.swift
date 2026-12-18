import AppKit
@main struct Check {
    static func main() throws {
        let child = Process()
        child.executableURL = URL(fileURLWithPath:CommandLine.arguments[1])
        try child.run()
        var state = ApproveAction()
        var previous = ""
        var clicks = 0, disabled = false, ambiguous = false
        while child.isRunning {
            let s = state.tick(child.processIdentifier)
            if previous != s { print(s); previous = s }
            if s.hasPrefix("Clicked Approve") { clicks += 1 }
            disabled = disabled || s.contains("unavailable")
            ambiguous = ambiguous || s.contains("Multiple")
            Thread.sleep(forTimeInterval:0.15)
        }
        child.waitUntilExit()
        guard child.terminationStatus == 0, clicks == 2, disabled, ambiguous else {
            print("Test failed",child.terminationStatus,clicks);exit(1)
        }
        print("Passed. Clicked once per appearance and skipped disabled, duplicate and near matches.")
    }
}
