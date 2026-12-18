import AppKit
import ApplicationServices

// Shared read-only AX inspection.
func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
    return value
}

func isTarget(_ name: String) -> Bool {
    name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "approve"
}

func matchingAttribute(_ element: AXUIElement) -> String? {
    for key in [kAXTitleAttribute, kAXDescriptionAttribute, "AXLabel", kAXValueAttribute] {
        if let name = attribute(element, key) as? String, isTarget(name) { return key }
    }
    if let label = attribute(element, kAXTitleUIElementAttribute),
       CFGetTypeID(label) == AXUIElementGetTypeID(),
       let name = attribute(label as! AXUIElement, kAXValueAttribute) as? String, isTarget(name) {
        return "AXTitleUIElement"
    }
    return nil
}

struct Report {
    var buttons = 0
    var hits = [String]()
    var matches = [AXUIElement]()
    var status = ""
}

func inspect(_ pid: pid_t) -> Report {
    var result = Report()
    let app = AXUIElementCreateApplication(pid)
    AXUIElementSetMessagingTimeout(app, 0.35)
    var value: CFTypeRef?
    let code = AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value)
    guard code == .success, let windows = value as? [AXUIElement] else {
        result.status = "Cannot read window list (AX \(code.rawValue))"
        return result
    }
    if windows.isEmpty { result.status = "No readable windows"; return result }
    var pending = windows
    var seen = Set<AXUIElement>()
    let start = ProcessInfo.processInfo.systemUptime
    var partial = false
    while let node = pending.popLast() {
        if seen.count >= 12000 || ProcessInfo.processInfo.systemUptime - start > 3 {
            result.status = "Scan limit reached. Results may be incomplete."
            break
        }
        guard seen.insert(node).inserted else { continue }
        let role = attribute(node, kAXRoleAttribute) as? String
        if role == nil { partial = true }
        if attribute(node, "AXHidden") as? Bool == true { continue }
        if role == kAXWindowRole && attribute(node,"AXMinimized") as? Bool == true { continue }
        if role == kAXButtonRole {
            result.buttons += 1
            if let key = matchingAttribute(node) {
                var actions: CFArray?
                let readable = AXUIElementCopyActionNames(node, &actions) == .success
                let press = readable ? ((actions as? [String] ?? []).contains(kAXPressAction) ? "supported" : "unsupported") : "unknown"
                let enabled = (attribute(node, kAXEnabledAttribute) as? Bool).map { $0 ? "yes" : "no" } ?? "unknown"
                result.matches.append(node)
                result.hits.append("AXButton · Approve (\(key)) · AXPress \(press) · Enabled \(enabled)")
            }
        }
        var children: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(node, kAXChildrenAttribute as CFString, &children)
        if let list = children as? [AXUIElement] {
            pending.append(contentsOf: list)
        } else if ![.attributeUnsupported, .noValue].contains(status) {
            partial = true
        }
    }
    if partial && result.status.isEmpty { result.status = "Some elements are unreadable" }
    return result
}
