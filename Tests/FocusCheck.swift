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
    print("初始焦点",read(input,"AXFocused") ?? "-")
    let sub = deliverPrompt(input,pid:pid,report:{print($0)})
    Thread.sleep(forTimeInterval:0.4)
    print("动作",sub,"当前焦点",read(input,"AXFocused") ?? "-")
    guard sub == .returned, process.isRunning, read(input,"AXValue") as? String == "" else {exit(1)}
    print("无发送按钮时已定向提交，模拟接收端验证通过")
 }
}
