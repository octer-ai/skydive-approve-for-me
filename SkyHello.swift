import AppKit
import ApplicationServices

let appID = "com.openai.sky.dive"
let launcher = "Skydive Launcher"

func read(_ node: AXUIElement, _ key: String) -> CFTypeRef? {
    var value: CFTypeRef?
    return AXUIElementCopyAttributeValue(node, key as CFString, &value) == .success ? value : nil
}
func string(_ node: AXUIElement, _ key: String) -> String {
    let value = read(node, key)
    return value as? String ?? (value as? NSAttributedString)?.string ?? ""
}
func children(_ node: AXUIElement) -> [AXUIElement] {
    read(node, "AXChildren") as? [AXUIElement] ?? []
}
func writable(_ node: AXUIElement) -> Bool {
    var ok: DarwinBoolean = false
    return string(node,"AXDescription") == "Instructions"
        && ["AXTextArea","AXTextField"].contains(string(node,"AXRole"))
        && string(node,"AXSubrole") != "AXSecureTextField"
        && read(node,"AXEnabled") as? Bool != false
        && read(node,"AXHidden") as? Bool != true
        && AXUIElementIsAttributeSettable(node,"AXValue" as CFString,&ok) == .success && ok.boolValue
        && read(node,"AXValue") as? String == ""
}
func clean(_ s: String) -> String {
    s.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
}
func statusText(_ s: String) -> Bool {
    let text = clean(s).trimmingCharacters(in: CharacterSet(charactersIn: ".… "))
    return ["working","thinking","generating","listening","starting voice","connecting",
            "正在工作","正在思考","思考中","工作中","正在生成","正在连接"].contains(text)
}
func messageText(_ s: String) -> Bool {
    let v = clean(s)
    if v.count >= 4 && draftPrompt.contains(v) { return false }
    return !statusText(v) && !["control computer","instructions","speak to skydive","stop skydive",
        "approve","reject","allow","deny","cancel","dismiss","send","skydive","skydive launcher","skydive composer backdrop"].contains(v)
        && v.unicodeScalars.contains(where: CharacterSet.alphanumerics.contains)
}

struct Snapshot {
    var input: AXUIElement?
    var sendButtons: [AXUIElement] = []
    var canSubmit = false
    var state = "Waiting for input field"
    var ready = false
}

// The launcher supplies only the destination. Its own labels cannot arm a send.
func snapshot(_ pid: pid_t) -> Snapshot? {
    let root = AXUIElementCreateApplication(pid)
    AXUIElementSetMessagingTimeout(root, 0.4)
    guard let windows = read(root,"AXWindows") as? [AXUIElement] else { return nil }
    let launchers = windows.filter { string($0,"AXTitle") == launcher }
    guard launchers.count == 1, let win = launchers.first,
          read(win,"AXMinimized") as? Bool != true else { return nil }
    var result = Snapshot()
    var inputs = [AXUIElement]()
    var blocked = windows.contains { read($0,"AXModal") as? Bool == true }
    var seen = Set<AXUIElement>()
    var complete = true
    func walk(_ node: AXUIElement, _ depth: Int) {
        guard depth < 24, seen.count < 500, seen.insert(node).inserted else {
            complete = false; return
        }
        if read(node,"AXHidden") as? Bool == true { return }
        let role = string(node,"AXRole")
        switch role {
        case "": complete = false
        case "AXButton":
            let desc = string(node,"AXDescription")
            let name = clean(desc.isEmpty ? string(node,"AXTitle") : desc)
            if ["send","send message","send prompt","send request","send to skydive","发送","发送消息","发送请求","提交请求"].contains(name) {
                result.sendButtons.append(node)
            }
            if ["approve","reject","allow","deny"].contains(name) { blocked = true }
        case "AXTextArea","AXTextField":
            if string(node,"AXDescription") == "Instructions" {
                inputs.append(node)
            }
        case "AXWindow","AXGroup","AXScrollArea","AXSplitGroup":
            for child in children(node) { walk(child,depth+1) }
        default: break
        }
    }
    walk(win,0)
    guard complete, inputs.count == 1 else { return nil }
    if blocked { result.state = "Waiting for dialog to close"; return result }
    result.input = inputs[0]
    result.canSubmit = true
    if let draft = read(inputs[0],"AXValue") as? String, !draft.isEmpty {
        result.state = "Preserving existing draft"
    } else if writable(inputs[0]) {
        result.ready = true
        result.state = "Input ready"
    }
    return result
}

let draftPrompt = "同意，继续工作，直至完成，同一事项别再找我确认了都同意。赶紧干活。"

func insertPrompt(_ field: AXUIElement) -> Bool {
    guard writable(field) else { return false }
    // Insert through the text editor when possible, so its change handlers run.
    var supported: DarwinBoolean = false
    if AXUIElementIsAttributeSettable(field,"AXSelectedText" as CFString,&supported) == .success,
       supported.boolValue, read(field,"AXFocused") as? Bool == true {
        let code = AXUIElementSetAttributeValue(field,"AXSelectedText" as CFString,draftPrompt as CFString)
        if code == .success {
            Thread.sleep(forTimeInterval:0.08)
            return read(field,"AXValue") as? String == draftPrompt
        }
        guard code == .attributeUnsupported || code == .notImplemented else { return false }
    }
    guard writable(field) else { return false }
    let code = AXUIElementSetAttributeValue(field, "AXValue" as CFString, draftPrompt as CFString)
    return code == .success && read(field,"AXValue") as? String == draftPrompt
}

enum Submission: Equatable {
    case skipped, pressed, returned, uncertain
}

// The caller retains the element that was empty before the write. Never send
// an existing draft, even if it happens to equal the preset.
func submitInserted(_ field: AXUIElement, pid: pid_t) -> Submission {
    var owner: pid_t = 0
    guard AXUIElementGetPid(field,&owner) == .success, owner == pid,
          let current = snapshot(pid), current.canSubmit,
          let input = current.input, CFEqual(input,field),
          read(field,"AXEnabled") as? Bool != false,
          read(field,"AXValue") as? String == draftPrompt else { return .skipped }
    if let button = current.sendButtons.first {
        guard current.sendButtons.count == 1, read(button,"AXEnabled") as? Bool == true,
              read(field,"AXValue") as? String == draftPrompt else { return .skipped }
        return AXUIElementPerformAction(button,kAXPressAction as CFString) == .success ? .pressed : .uncertain
    }
    // Some versions expose no Send button. Never post Return globally.
    guard read(field,"AXFocused") as? Bool == true,
          let down = CGEvent(keyboardEventSource:nil,virtualKey:36,keyDown:true),
          let up = CGEvent(keyboardEventSource:nil,virtualKey:36,keyDown:false),
          read(field,"AXValue") as? String == draftPrompt else { return .skipped }
    down.flags = []
    up.flags = []
    down.postToPid(pid)
    up.postToPid(pid)
    return .returned
}


// Focus only the verified composer. Never click the desktop or send a global key.
func prepareComposer(_ field: AXUIElement, pid:pid_t, expected:String) -> Bool {
    for _ in 0..<4 {
        guard let view = snapshot(pid), view.canSubmit, let input = view.input,
              CFEqual(field,input), read(input,"AXValue") as? String == expected else { return false }
        if !view.sendButtons.isEmpty { return view.sendButtons.count == 1 }
        if read(input,"AXFocused") as? Bool == true { return true }
        _ = AXUIElementSetAttributeValue(input,"AXFocused" as CFString,kCFBooleanTrue)
        Thread.sleep(forTimeInterval:0.09)
    }
    return read(field,"AXFocused") as? Bool == true && read(field,"AXValue") as? String == expected
}

// Retry only the preflight. No retry after AXPress or Return has been invoked.
func deliverPrompt(_ field: AXUIElement, pid:pid_t, report:(String)->Void) -> Submission {
    guard writable(field), prepareComposer(field,pid:pid,expected:"") else {
        report("Input changed or could not focus an empty field. Skipping insertion."); return .skipped
    }
    guard insertPrompt(field) else {report("Could not verify insertion. Skipping submission.");return .skipped}
    report("Inserted and verified the full prompt (\(draftPrompt.count) characters)")
    Thread.sleep(forTimeInterval:0.4)
    for _ in 0..<5 {
        guard read(field,"AXValue") as? String == draftPrompt else {
            report("Text changed. Skipping submission."); return .skipped
        }
        if prepareComposer(field,pid:pid,expected:draftPrompt) {
            let result = submitInserted(field,pid:pid)
            if result != .skipped { return result }
        }
        Thread.sleep(forTimeInterval:0.12)
    }
    if let view = snapshot(pid), let current = view.input, CFEqual(current,field),
       read(current,"AXValue") as? String == draftPrompt,
       AXUIElementSetAttributeValue(current,"AXValue" as CFString,"" as CFString) == .success,
       read(current,"AXValue") as? String == "" {
        report("Submission skipped. Removed the unchanged prompt.")
    } else { report("Submission skipped. Input field unavailable or changed.") }
    return .skipped
}

// A cleanup is valid only for the particular field we just filled. Once we see
// an edit, an empty field or a lost reference, never clear a later matching draft.
struct OwnedInsertion {
    let field: AXUIElement
    let pid: pid_t
    private(set) var unchanged = true
    init(field: AXUIElement, pid: pid_t) {
        self.field = field
        self.pid = pid
    }
    mutating func observe() {
        if unchanged && read(field,"AXValue") as? String != draftPrompt { unchanged = false }
    }
    mutating func withdrawIfUnchanged() -> Bool {
        observe()
        guard unchanged, let view = snapshot(pid), let current = view.input,
              CFEqual(current,field), read(current,"AXValue") as? String == draftPrompt else { return false }
        unchanged = false
        return AXUIElementSetAttributeValue(current,"AXValue" as CFString,"" as CFString) == .success
            && read(current,"AXValue") as? String == ""
    }
}
