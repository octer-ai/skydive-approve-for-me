import AppKit
@MainActor final class TestReceiver: NSObject {
    var hits = 0
    var phase = 0
    @objc func approve(_ sender: NSButton) {
        guard phase == hits+1, sender.title == "Approve", sender.tag == 1 else { exit(9) }
        hits += 1
    }
}
@main struct Fixture {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let receiver = TestReceiver()
        let win = NSWindow(contentRect:NSRect(x:60,y:80,width:360,height:180),styleMask:[.titled],backing:.buffered,defer:false)
        win.title = "Auto-approval test · Simulated buttons only"
        let good = NSButton(title:"Approve",target:receiver,action:#selector(TestReceiver.approve(_:)))
        good.tag = 1
        good.isEnabled = false
        let decoy = NSButton(title:"Approve All",target:receiver,action:#selector(TestReceiver.approve(_:)))
        let stack = NSStackView(views:[NSTextField(labelWithString:"Approve"),good,decoy])
        stack.orientation = .vertical
        stack.frame = win.contentView!.bounds
        win.contentView?.addSubview(stack)
        win.orderFrontRegardless()
        func later(_ delay:Double,_ work:@escaping @MainActor @Sendable ()->Void) {
            DispatchQueue.main.asyncAfter(deadline:.now()+delay,execute:work)
        }
        later(1.1) { decoy.title = "Approve"; good.isEnabled = true }
        later(2.1) { receiver.phase = 1; decoy.title = "Approve All" }
        later(3.6) { guard receiver.hits == 1 else { exit(10) }; good.title = "Cancel" }
        later(4.5) { receiver.phase = 2; good.title = "Approve" }
        later(5.9) { exit(receiver.hits == 2 ? 0 : 11) }
        app.run()
    }
}
