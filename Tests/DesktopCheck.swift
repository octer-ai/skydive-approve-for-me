import AppKit
import ScreenCaptureKit
@main struct Check {
 @MainActor static func main() async throws {
    _ = NSApplication.shared
    NSApp.setActivationPolicy(.accessory)
    var g = VisualGate()
    let a = TextBox(rect:CGRect(x:65,y:75,width:155,height:27),text:"已有标注")
    let b = TextBox(rect:CGRect(x:1300,y:760,width:250,height:27),text:"新文字")
    let c = TextBox(rect:CGRect(x:40,y:760,width:250,height:27),text:"另一条")
    g.update(1,[a],at:0,baseline:true)
    g.update(1,[a,b,c],at:1,baseline:false)
    precondition(g.pending == 2)
    var b2 = b
    b2.text += " 后续文字"
    g.update(1,[a,b2,c],at:3,baseline:false)
    g.update(1,[a,b2],at:4,baseline:false)
    precondition(g.due(at:5.999) == nil && g.due(at:6) == 3)
    g.finish(3)
    precondition(g.due(at:7.999) == nil && g.due(at:8) == 2)
    g.finish(2)
    g.update(1,[a,b],at:10,baseline:false)
    precondition(g.pending == 0)
    g.remove(1)
    g.update(1,[b],at:11,baseline:false)
    precondition(g.pending == 1)
    print("不同位置分别计时，旧标注和同框更新不重复触发")
    let process = Process()
    process.executableURL = URL(fileURLWithPath:CommandLine.arguments[1])
    try process.run()
    defer { if process.isRunning { process.terminate() } }
    let receiver = Process()
    receiver.executableURL = URL(fileURLWithPath:CommandLine.arguments[2])
    try receiver.run()
    defer { if receiver.isRunning { receiver.terminate() } }
    let watcher = DesktopMessages()
    defer { watcher.stop() }
    let start = ProcessInfo.processInfo.systemUptime
    var previous = "", attempts = 0, shown = false, gone = false
    for _ in 0..<108 {
        try await Task.sleep(for:.milliseconds(100))
        let now = ProcessInfo.processInfo.systemUptime
        if watcher.count == 0 {
            let content = try await SCShareableContent.excludingDesktopWindows(true,onScreenWindowsOnly:true)
            if let panel = content.windows.first(where: { $0.owningApplication?.processID == process.processIdentifier && $0.windowLayer == 102 }) {
                watcher.attach(panel,baseline:true)
            }
        }
        let line = "已连接 \(watcher.online) · 可见 \(watcher.gate.visible) · 待发送 \(watcher.gate.pending) · \(watcher.failure)"
        if line != previous {print(String(format:"%.2f",now-start),line); fflush(stdout);previous=line}
        if watcher.gate.visible>0 { shown = true }
        if shown && watcher.gate.visible==0 && watcher.gate.pending==1 { gone = true }
        if let id = watcher.gate.due(at:now) {
            print("模拟触发",now-start)
            precondition(now-start >= 7 && gone)
            watcher.finish(id)
            let pid = receiver.processIdentifier
            guard let snap = snapshot(pid), snap.ready, let field = snap.input,
                  deliverPrompt(field,pid:pid,report:{print($0)}) == .pressed else { print("模拟接收端失败");exit(1) }
            try await Task.sleep(for:.milliseconds(230))
            guard receiver.isRunning, read(field,"AXValue") as? String == "" else { exit(1) }
            print("模拟输入框已收到并清空预设原文")
            attempts += 1
        }
    }
    guard attempts == 1 && shown && gone else {print("测试失败");exit(1)}
    print("独立文字框识别、消失后计时、仅触发一次通过")
 }
}
