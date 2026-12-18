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
    print("Independent timers passed. Existing labels and text updates did not trigger duplicate replies.")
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
        let line = "Connected \(watcher.online) · Visible \(watcher.gate.visible) · Pending \(watcher.gate.pending) · \(watcher.failure)"
        if line != previous {print(String(format:"%.2f",now-start),line); fflush(stdout);previous=line}
        if watcher.gate.visible>0 { shown = true }
        if shown && watcher.gate.visible==0 && watcher.gate.pending==1 { gone = true }
        if let id = watcher.gate.due(at:now) {
            print("Simulated trigger",now-start)
            precondition(now-start >= 7 && gone)
            watcher.finish(id)
            let pid = receiver.processIdentifier
            guard let snap = snapshot(pid), snap.ready, let field = snap.input,
                  deliverPrompt(field,pid:pid,report:{print($0)}) == .pressed else { print("Simulated receiver failed");exit(1) }
            try await Task.sleep(for:.milliseconds(230))
            guard receiver.isRunning, read(field,"AXValue") as? String == "" else { exit(1) }
            print("Simulated receiver accepted and cleared the prompt")
            attempts += 1
        }
    }
    guard attempts == 1 && shown && gone else {print("Test failed");exit(1)}
    print("Passed. Detected the label and triggered once after it disappeared.")
 }
}
