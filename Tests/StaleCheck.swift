import AppKit
@main struct Check {
 static func main() throws {
    let process = Process()
    process.executableURL = URL(fileURLWithPath:CommandLine.arguments[1])
    process.arguments = ["--ignore-submit"]
    try process.run()
    defer { if process.isRunning { process.terminate() } }
    Thread.sleep(forTimeInterval:0.8)
    let pid = process.processIdentifier
    guard let s=snapshot(pid),s.ready,let input=s.input else {exit(2)}
    guard deliverPrompt(input,pid:pid,report:{print($0)}) == .pressed else {exit(3)}
    var first = OwnedInsertion(field:input,pid:pid)
    for _ in 1...30 {Thread.sleep(forTimeInterval:0.2);first.observe()}
    guard first.unchanged, first.withdrawIfUnchanged(), snapshot(pid)?.ready == true else {exit(4)}
    print("Removed the undelivered prompt. The field is ready for the next reply.")
    guard insertPrompt(input) else {exit(5)}
    var second = OwnedInsertion(field:input,pid:pid)
    guard AXUIElementSetAttributeValue(input,"AXValue" as CFString,"手动草稿" as CFString) == .success else {exit(6)}
    second.observe()
    guard !second.withdrawIfUnchanged(),read(input,"AXValue") as? String == "手动草稿" else {exit(7)}
    guard AXUIElementSetAttributeValue(input,"AXValue" as CFString,draftPrompt as CFString) == .success,
          !second.withdrawIfUnchanged(),read(input,"AXValue") as? String == draftPrompt else {exit(8)}
    print("Preserved user edits and manually retyped text.")
 }
}
