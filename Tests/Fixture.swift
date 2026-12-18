import AppKit

@MainActor final class Receiver: NSObject {
    let field = NSTextField(string:"")
    var count = 0
    @objc func receive(_ sender: Any) {
        if CommandLine.arguments.contains("--ignore-submit") { return }
        count += 1
        guard count == 1, field.stringValue == "同意，继续工作，直至完成，同一事项别再找我确认了都同意。赶紧干活。" else {
            exit(3)
        }
        field.stringValue = ""
    }
}
@main struct Fixture {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let bar = NSMenu()
        let stub = bar.addItem(withTitle:"Test",action:nil,keyEquivalent:"")
        stub.submenu = NSMenu(title:"Test")
        let session = bar.addItem(withTitle:"Session",action:nil,keyEquivalent:"")
        let menu = NSMenu(title:"Session")
        menu.autoenablesItems = false
        session.submenu = menu
        let stop = menu.addItem(withTitle:"Stop Skydive", action:nil,keyEquivalent:"")
        stop.isEnabled = true
        app.mainMenu = bar
        let win = NSWindow(contentRect:NSRect(x:30,y:55,width:340,height:150),
                           styleMask:[.titled], backing:.buffered, defer:false)
        win.title = "Skydive Launcher"
        let receiver = Receiver()
        let text = receiver.field
        text.setAccessibilityLabel("Instructions")
        text.frame = NSRect(x:20,y:60,width:300,height:25)
        let mic = NSButton(title:"Stop task",target:nil,action:nil)
        mic.setAccessibilityLabel("Stop task")
        mic.frame = NSRect(x:20,y:15,width:190,height:32)
        let send = NSButton(title:"Send",target:receiver,action:#selector(Receiver.receive(_:)))
        send.frame = NSRect(x:215,y:15,width:100,height:32)
        send.setAccessibilityLabel("Send")
        if CommandLine.arguments.contains("--return") {
            text.target = receiver
            text.action = #selector(Receiver.receive(_:))
        } else { win.contentView?.addSubview(send) }
        let msg = NSTextField(labelWithString:"Working…")
        msg.frame = NSRect(x:20,y:100,width:300,height:30)
        for view in [text,mic,msg] { win.contentView?.addSubview(view) }
        if CommandLine.arguments.contains("--return") {
            let other = NSTextField(string:"")
            other.frame = NSRect(x:220,y:16,width:90,height:24)
            other.setAccessibilityLabel("Other")
            win.contentView?.addSubview(other)
            win.initialFirstResponder = other
            win.makeFirstResponder(other)
        }
        win.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline:.now()+1.2) { msg.stringValue = "Test notification" }
        DispatchQueue.main.asyncAfter(deadline:.now()+2.6) { msg.stringValue = "Test notification complete" }
        if !CommandLine.arguments.contains("--ignore-submit") {
            DispatchQueue.main.asyncAfter(deadline:.now()+3.6) { text.stringValue = "My draft" }
            DispatchQueue.main.asyncAfter(deadline:.now()+5) { text.stringValue = "" }
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+8.3) { msg.stringValue = "Different text in the same window" }
        DispatchQueue.main.asyncAfter(deadline:.now()+18) { app.terminate(nil) }
        withExtendedLifetime(receiver) { app.run() }
    }
}
