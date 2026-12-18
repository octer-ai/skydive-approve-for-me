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
            if s.hasPrefix("已执行") { clicks += 1 }
            disabled = disabled || s.contains("不可用")
            ambiguous = ambiguous || s.contains("多个")
            Thread.sleep(forTimeInterval:0.15)
        }
        child.waitUntilExit()
        guard child.terminationStatus == 0, clicks == 2, disabled, ambiguous else {
            print("测试失败",child.terminationStatus,clicks);exit(1)
        }
        print("测试通过 · 两次独立出现各点击一次，禁用、重名及近似按钮均未操作")
    }
}
