import AppKit
@main struct Check {
    static func main() throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath:CommandLine.arguments[1])
        try process.run()
        defer { if process.isRunning {process.terminate()} }
        var count = 0, sawDraft = false
        for _ in 0..<90 {
            Thread.sleep(forTimeInterval:0.1)
            guard let snap = snapshot(process.processIdentifier) else { continue }
            if snap.state == "保留已有草稿" { sawDraft = true }
            if snap.ready && sawDraft && count == 0 {
                guard let field = snap.input, insertPrompt(field),
                      read(field,"AXValue") as? String == "同意，继续工作，直至完成，同一事项别再找我确认了都同意。赶紧干活。" else {
                    print("模拟输入失败",sawDraft); exit(1)
                }
                let pid = process.processIdentifier
                guard AXUIElementSetAttributeValue(field, "AXValue" as CFString, "Edited draft" as CFString) == .success,
                      submitInserted(field,pid:pid) == .skipped,
                      read(field,"AXValue") as? String == "Edited draft",
                      AXUIElementSetAttributeValue(field, "AXValue" as CFString, "" as CFString) == .success,
                      insertPrompt(field),
                      submitInserted(field,pid:pid) == .pressed else {
                    print("模拟发送检查失败"); exit(1)
                }
                Thread.sleep(forTimeInterval:0.25)
                guard read(field,"AXValue") as? String == "",
                      submitInserted(field,pid:pid) == .skipped else {
                    print("未清空或触发重复发送"); exit(1)
                }
                count += 1
            }
        }
        guard count == 1 else {print("模拟写入次数错误",count);exit(1)}
        print("模拟发送通过，已修改的草稿不发送，完整中文原文只提交一次")
    }
}
