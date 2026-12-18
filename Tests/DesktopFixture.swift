import AppKit
@main struct Fixture {
 @MainActor static func main() {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let window = NSPanel(contentRect:NSScreen.main!.frame, styleMask:[.borderless,.nonactivatingPanel], backing:.buffered, defer:false)
    window.ignoresMouseEvents = true
    window.isOpaque = false
    window.backgroundColor = .clear
    window.hasShadow = false
    window.hidesOnDeactivate = false
    window.level = NSWindow.Level(rawValue:102)
    let pin = NSView(frame:NSRect(x:0,y:0,width:8,height:8))
    pin.wantsLayer = true
    pin.layer?.backgroundColor = NSColor.gray.cgColor
    window.contentView!.addSubview(pin)
    window.orderFrontRegardless()
    let label = NSTextField(labelWithString:"  独立悬浮消息测试  ")
    label.font = NSFont.systemFont(ofSize:23)
    label.drawsBackground = true
    label.textColor = .black
    label.backgroundColor = .white
    label.frame = NSRect(x:(window.frame.width-360)/2,y:window.frame.height*0.68,width:360,height:40)
    DispatchQueue.main.asyncAfter(deadline:.now()+2) { window.contentView!.addSubview(label) }
    DispatchQueue.main.asyncAfter(deadline:.now()+3) { label.stringValue = "  独立悬浮消息测试 完成  " }
    DispatchQueue.main.asyncAfter(deadline:.now()+3.55) { label.removeFromSuperview() }
    DispatchQueue.main.asyncAfter(deadline:.now()+17) { app.terminate(nil) }
    app.run()
 }
}
