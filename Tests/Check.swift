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
            if snap.state == "Preserving existing draft" { sawDraft = true }
            if snap.ready && sawDraft && count == 0 {
                guard let field = snap.input, insertPrompt(field),
                      read(field,"AXValue") as? String == "同意，继续工作，直至完成，同一事项别再找我确认了都同意。赶紧干活。" else {
                    print("Simulated insertion failed",sawDraft); exit(1)
                }
                let pid = process.processIdentifier
                guard AXUIElementSetAttributeValue(field, "AXValue" as CFString, "Edited draft" as CFString) == .success,
                      submitInserted(field,pid:pid) == .skipped,
                      read(field,"AXValue") as? String == "Edited draft",
                      AXUIElementSetAttributeValue(field, "AXValue" as CFString, "" as CFString) == .success,
                      insertPrompt(field),
                      submitInserted(field,pid:pid) == .pressed else {
                    print("Simulated submission check failed"); exit(1)
                }
                Thread.sleep(forTimeInterval:0.25)
                guard read(field,"AXValue") as? String == "",
                      submitInserted(field,pid:pid) == .skipped else {
                    print("Input was not cleared or a duplicate was sent"); exit(1)
                }
                count += 1
            }
        }
        guard count == 1 else {print("Unexpected insertion count",count);exit(1)}
        print("Passed. Preserved edited drafts and submitted the full Chinese prompt once.")
    }
}
