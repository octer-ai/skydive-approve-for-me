import AppKit
@main struct FocusCheck {
 static func main() throws {
    let process = Process()
    process.executableURL = URL(fileURLWithPath:CommandLine.arguments[1])
    process.arguments = ["--return"]
    try process.run()
    defer { if process.isRunning {process.terminate()} }
    Thread.sleep(forTimeInterval:0.8)
    let pid = process.processIdentifier
    guard let view=snapshot(pid), view.sendButtons.isEmpty, let input = view.input, view.ready else { exit(2) }
    guard read(input,"AXFocused") as? Bool == false else {exit(4)}
    print("Initial focus",read(input,"AXFocused") ?? "-")
    let sub = deliverPrompt(input,pid:pid,report:{print($0)})
    Thread.sleep(forTimeInterval:0.4)
    print("Action",sub,"Current focus",read(input,"AXFocused") ?? "-")
    guard sub == .returned, process.isRunning, read(input,"AXValue") as? String == "" else {exit(1)}
    print("Passed. The receiver accepted Return without a Send button.")
 }
}
