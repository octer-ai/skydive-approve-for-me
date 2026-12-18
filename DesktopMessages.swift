import AppKit
import ScreenCaptureKit
import Vision
import VideoToolbox

struct TextBox {
    var rect: CGRect
    var text: String
}

enum OverlayOCR {
    // Restrict recognition to the nontransparent part of the app's own window.
    static func boxes(_ pixels: CVPixelBuffer) throws -> [TextBox] {
        let w = CVPixelBufferGetWidth(pixels), h = CVPixelBufferGetHeight(pixels)
        guard CVPixelBufferGetPixelFormatType(pixels) == kCVPixelFormatType_32BGRA else { return [] }
        CVPixelBufferLockBaseAddress(pixels,.readOnly)
        let row = CVPixelBufferGetBytesPerRow(pixels)
        let bytes = CVPixelBufferGetBaseAddress(pixels)!.assumingMemoryBound(to:UInt8.self)
        var x0 = w, y0 = h, x1 = 0, y1 = 0, dots = 0
        for y in stride(from:0,to:h,by:2) {
            let p = bytes.advanced(by:y*row)
            for x in stride(from:0,to:w,by:2) where p[x*4+3] > 55 {
                x0 = min(x0,x); x1 = max(x1,x); y0 = min(y0,y); y1 = max(y1,y); dots += 1
            }
        }
        CVPixelBufferUnlockBaseAddress(pixels,.readOnly)
        guard x1-x0 >= 30, y1-y0 >= 9, dots >= 80 else { return [] }
        if w > 1000 && h > 650 && dots > w*h/7 { return [] }
        let crop = CGRect(x:x0-14,y:y0-14,width:x1-x0+30,height:y1-y0+30)
            .intersection(CGRect(x:0,y:0,width:w,height:h))
        var img: CGImage?
        guard VTCreateCGImageFromCVPixelBuffer(pixels,options:nil,imageOut:&img) == noErr,
              let region = img?.cropping(to:crop) else { return [] }
        let req = VNRecognizeTextRequest()
        req.recognitionLevel = .accurate
        req.recognitionLanguages = ["zh-Hans","en-US"]
        req.minimumTextHeight = 0.004
        try VNImageRequestHandler(cgImage:region).perform([req])
        var output = [TextBox]()
        for o in req.results ?? [] {
            guard let c = o.topCandidates(1).first, c.confidence >= 0.35,
                  messageText(c.string), c.string.filter({ $0.isLetter || $0.isNumber }).count >= 2 else { continue }
            let b = o.boundingBox
            let rect = CGRect(x:crop.minX+b.minX*crop.width, y:crop.minY+(1-b.maxY)*crop.height,
                              width:b.width*crop.width, height:b.height*crop.height)
            if let i = output.firstIndex(where:{ $0.rect.insetBy(dx:-15,dy:-max(12,rect.height)).intersects(rect) }) {
                output[i].rect = output[i].rect.union(rect)
                output[i].text += "\n" + c.string
            } else { output.append(TextBox(rect:rect,text:c.string)) }
        }
        return output
    }
}

// Each physical appearance gets its own ID. Movement, wrapping and streaming
// updates retain the ID. Absence doesn't invalidate an already scheduled send.
struct VisualGate {
    struct Track {
        let id: Int
        var box: TextBox
        var deadline: TimeInterval?
        var absentSince: TimeInterval?
    }
    var tracks: [CGWindowID:[Track]] = [:]
    private var closed = [Int:TimeInterval]()
    private var serial = 0
    var pending: Int { closed.count + tracks.values.flatMap { $0 }.filter { $0.deadline != nil }.count }
    var visible: Int { tracks.values.flatMap { $0 }.filter { $0.absentSince == nil }.count }
    mutating func update(_ window:CGWindowID, _ boxes:[TextBox], at now:TimeInterval, baseline:Bool) {
        var old = tracks[window] ?? []
        var next = [Track]()
        for box in boxes {
            let matches = old.indices.filter { i in
                let t = old[i]
                if let absent = t.absentSince, now-absent >= 0.65 { return false }
                return t.box.rect.insetBy(dx:-10,dy:-10).intersects(box.rect) || t.box.text == box.text
            }
            let closest = matches.min { i,j in
                let a=old[i].box.rect, b=old[j].box.rect
                return hypot(a.midX-box.rect.midX,a.midY-box.rect.midY) < hypot(b.midX-box.rect.midX,b.midY-box.rect.midY)
            }
            if let i = closest {
                var item = old.remove(at:i)
                if item.deadline != nil && item.box.text != box.text { item.deadline = now+5 }
                item.box = box
                item.absentSince = nil
                next.append(item)
            } else {
                serial += 1
                next.append(Track(id:serial,box:box,deadline:baseline ? nil : now+5))
            }
        }
        for var item in old {
            if item.absentSince == nil { item.absentSince = now }
            if now - item.absentSince! >= 0.65 {
                if let d = item.deadline { closed[item.id] = d }
            } else { next.append(item) }
        }
        tracks[window] = next.isEmpty ? nil : next
    }
    mutating func remove(_ window:CGWindowID) {
        for item in tracks.removeValue(forKey:window) ?? [] {
            if let d = item.deadline { closed[item.id] = d }
        }
    }
    func due(at now:TimeInterval) -> Int? {
        let active = tracks.values.flatMap { $0 }.filter { ($0.deadline ?? .infinity) <= now }.map(\.id)
        return (active + closed.filter { $0.value <= now }.keys).min()
    }
    mutating func finish(_ id:Int) {
        closed.removeValue(forKey:id)
        for key in Array(tracks.keys) {
            if let index = tracks[key]?.firstIndex(where: { $0.id == id }) { tracks[key]![index].deadline = nil }
        }
    }
}

final class LayerOutput: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
    let queue = DispatchQueue(label:"SkyHello.layer",qos:.userInitiated)
    let received: @MainActor @Sendable ([TextBox]?,TimeInterval) -> Void
    init(received: @escaping @MainActor @Sendable ([TextBox]?,TimeInterval) -> Void) { self.received = received }
    func stream(_ stream: SCStream, didStopWithError error: Error) {
        Task { @MainActor in received(nil,0) }
    }
    func stream(_ stream: SCStream, didOutputSampleBuffer sample: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, let info = (CMSampleBufferGetSampleAttachmentsArray(sample,createIfNecessary:false) as? [[SCStreamFrameInfo:Any]])?.first,
              let status = info[.status] as? Int else { return }
        let stamp = ProcessInfo.processInfo.systemUptime
        if status == SCFrameStatus.blank.rawValue {
            Task { @MainActor in received([],stamp) }
            return
        }
        guard status == SCFrameStatus.complete.rawValue, let buffer = sample.imageBuffer else { return }
        autoreleasepool {
            do {
                let boxes = try OverlayOCR.boxes(buffer)
                Task { @MainActor in received(boxes,stamp) }
            } catch { Task { @MainActor in received(nil,0) } }
        }
    }
}

@MainActor final class DesktopMessages {
    private struct Capture {
        let stream: SCStream
        let output: LayerOutput
        let generation: Int
        var initial: Bool
        var first = true
    }
    private var active = [CGWindowID:Capture]()
    private var seen = Set<CGWindowID>()
    private var disconnected = [CGWindowID:TimeInterval]()
    private var generation = 0
    private var initialized = false
    private var scanning = false
    private var lastScan = -Double.infinity
    private var stopped = false
    private(set) var gate = VisualGate()
    private(set) var failure = ""
    private(set) var frameCount = 0
    var diagnostic: ((String)->Void)?
    var count: Int { active.count }
    var online: Int { active.values.filter { !$0.first }.count }
    func finish(_ id:Int) { gate.finish(id) }
    func stop() {
        stopped = true
        for capture in active.values { capture.stream.stopCapture(completionHandler:nil) }
        active.removeAll()
    }
    func poll(_ pid:pid_t, now:TimeInterval) {
        guard !stopped, !scanning, now-lastScan >= 0.8 else { return }
        guard CGPreflightScreenCaptureAccess() else { failure = "Screen Recording permission required"; return }
        scanning = true
        lastScan = now
        Task {
            defer { scanning = false }
            do {
                let content = try await SCShareableContent.excludingDesktopWindows(true,onScreenWindowsOnly:true)
                guard !stopped else { return }
                let panels = content.windows.filter { w in
                    w.owningApplication?.processID == pid && w.owningApplication?.bundleIdentifier == appID
                    && [102,106].contains(w.windowLayer) && (w.title ?? "").isEmpty
                    && w.frame.width >= 320 && w.frame.height >= 240
                }
                let ids = Set(panels.map(\.windowID))
                for id in Array(active.keys) where !ids.contains(id) {
                    detach(id)
                    disconnected[id] = now
                }
                // During a brief window-server disconnect retain IDs, deadlines
                // and sent flags. Reattaching is not a new annotation.
                for (id, since) in disconnected where !ids.contains(id) && now-since > 3 {
                    gate.remove(id)
                    seen.remove(id)
                    disconnected.removeValue(forKey:id)
                }
                for id in ids { disconnected.removeValue(forKey:id) }
                for panel in panels where active[panel.windowID] == nil {
                    attach(panel, baseline:!initialized || (seen.contains(panel.windowID) && gate.tracks[panel.windowID] == nil))
                }
                initialized = true
                if online == count { failure = "" }
            } catch { failure = "Could not list overlays. Retrying." }
        }
    }
    private func detach(_ id: CGWindowID) {
        active.removeValue(forKey:id)?.stream.stopCapture(completionHandler:nil)
    }
    func attach(_ window:SCWindow, baseline:Bool) {
        let id = window.windowID
        generation += 1
        let token = generation
        let output = LayerOutput { [weak self] boxes,stamp in
            guard let self, self.active[id]?.generation == token else { return }
            guard let boxes else {
                self.failure = "Could not read overlay. Reconnecting."
                self.active.removeValue(forKey:id)?.stream.stopCapture(completionHandler:nil)
                return
            }
            self.frameCount += 1
            let initial = self.active[id]!.first && self.active[id]!.initial
            self.active[id]!.first = false
            let old = self.gate.tracks[id] ?? []
            self.gate.update(id,boxes,at:stamp,baseline:initial)
            for track in self.gate.tracks[id] ?? [] where track.deadline != nil && track.absentSince == nil {
                if !old.contains(where: { $0.id == track.id }) {
                    let rect = track.box.rect
                    self.diagnostic?("New label #\(track.id) · Layer \(id) · Center (\(Int(rect.midX)), \(Int(rect.midY))) · \(Int(rect.width))×\(Int(rect.height)) · Timer started")
                }
            }
        }
        let config = SCStreamConfiguration()
        config.width = Int(window.frame.width)
        config.height = Int(window.frame.height)
        config.showsCursor = false
        config.backgroundColor = CGColor.clear
        config.ignoreShadowsSingleWindow = true
        config.shouldBeOpaque = false
        config.minimumFrameInterval = CMTime(value:1,timescale:6)
        config.pixelFormat = kCVPixelFormatType_32BGRA
        config.queueDepth = 4
        let stream = SCStream(filter:SCContentFilter(desktopIndependentWindow:window),configuration:config,delegate:output)
        do {
            try stream.addStreamOutput(output,type:.screen,sampleHandlerQueue:output.queue)
            active[id] = Capture(stream:stream,output:output,generation:token,initial:baseline)
            seen.insert(id)
            stream.startCapture { [weak self] error in
                if error != nil {
                    Task { @MainActor in
                        guard let self, self.active[id]?.generation == token else { return }
                        self.active.removeValue(forKey:id)
                        self.failure = "Could not start overlay capture. Retrying."
                    }
                }
            }
        } catch { failure = "Could not register window observer" }
    }
}
