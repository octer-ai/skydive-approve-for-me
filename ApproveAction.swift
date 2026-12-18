import AppKit
import ApplicationServices

// Never use coordinates, keyboard shortcuts or OCR to authorize a request.
func exactApprove(_ button: AXUIElement, pid: pid_t) -> Bool {
    var owner: pid_t = 0
    guard AXUIElementGetPid(button,&owner) == .success, owner == pid,
          attribute(button,kAXRoleAttribute) as? String == kAXButtonRole,
          attribute(button,kAXEnabledAttribute) as? Bool == true,
          attribute(button,"AXHidden") as? Bool != true else { return false }
    var names = [String]()
    for key in [kAXTitleAttribute,kAXDescriptionAttribute,"AXLabel",kAXValueAttribute] {
        if let value = attribute(button,key) as? String,
           !value.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty {
            names.append(value)
        }
    }
    // A matching description must not override a conflicting visible title.
    guard !names.isEmpty ? names.allSatisfy(isTarget) : matchingAttribute(button) == "AXTitleUIElement" else { return false }
    var actions: CFArray?
    return AXUIElementCopyActionNames(button,&actions) == .success
        && (actions as? [String] ?? []).contains(kAXPressAction)
}

struct ApproveAction {
    private var pressed = false
    private var missing = 0
    private var candidate: AXUIElement?
    private var lastPid: pid_t?
    mutating func tick(_ pid: pid_t) -> String {
        if lastPid != pid {
            self = ApproveAction()
            lastPid = pid
        }
        let report = inspect(pid)
        guard report.status.isEmpty else {
            candidate = nil
            missing = 0
            return "Skipped · " + report.status
        }
        guard !report.matches.isEmpty else {
            candidate = nil
            missing += 1
            if missing >= 2 { pressed = false }
            return "Waiting for Approve · Buttons scanned \(report.buttons)"
        }
        missing = 0
        guard !pressed else { return "Already handled. Waiting for the button to disappear." }
        guard report.matches.count == 1, let button = report.matches.first else {
            candidate = nil
            return "Multiple Approve buttons found. Skipping."
        }
        guard exactApprove(button,pid:pid) else {
            candidate = nil
            return "Button unavailable or label ambiguous. Skipping."
        }
        guard let previous = candidate, CFEqual(previous,button) else {
            candidate = button
            return "Found one Approve button. Checking again."
        }
        candidate = nil
        pressed = true
        let code = AXUIElementPerformAction(button,kAXPressAction as CFString)
        return code == .success ? "Clicked Approve" : "Click unconfirmed (AX \(code.rawValue)). Skipping retries."
    }
}
