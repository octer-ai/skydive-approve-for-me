import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 360, height: 140),
                      styleMask: [.titled], backing: .buffered, defer: false)
window.title = "Read-only probe test · Closes automatically"
let approve = NSButton(title: "Approve", target: nil, action: nil)
let other = NSButton(title: "Approve All", target: nil, action: nil)
let stack = NSStackView(views: [NSTextField(labelWithString: "Approve"), approve, other])
stack.orientation = .vertical
stack.frame = window.contentView!.bounds
window.contentView?.addSubview(stack)
window.center()
window.orderFrontRegardless()
DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) { approve.isEnabled = false }
DispatchQueue.main.asyncAfter(deadline: .now() + 3.7) { approve.title = "Cancel" }
DispatchQueue.main.asyncAfter(deadline: .now() + 5.7) { app.terminate(nil) }
app.run()
