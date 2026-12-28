// Records what the screen shows inside another process's window and classifies
// every composited frame by color.
// Usage: capture <pid> <output-dir>
import AppKit
import ScreenCaptureKit

let pid = pid_t(CommandLine.arguments[1])!
let out = URL(fileURLWithPath: CommandLine.arguments[2])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
let names = ["red", "green", "blue", "black", "white", "other"]

final class Recorder: NSObject, SCStreamOutput {
    var rows = ["ms," + names.joined(separator: ",")]
    var saved = 0
    var start: Double?

    func stream(_ stream: SCStream, didOutputSampleBuffer buffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen,
              let info = (CMSampleBufferGetSampleAttachmentsArray(buffer, createIfNecessary: false)
                  as? [[SCStreamFrameInfo: Any]])?.first,
              let raw = info[.status] as? Int, SCFrameStatus(rawValue: raw) == .complete,
              let pixels = buffer.imageBuffer else { return }
        let ms = CMSampleBufferGetPresentationTimeStamp(buffer).seconds * 1000
        if start == nil { start = ms }
        CVPixelBufferLockBaseAddress(pixels, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixels, .readOnly) }
        let width = CVPixelBufferGetWidth(pixels), height = CVPixelBufferGetHeight(pixels)
        let stride = CVPixelBufferGetBytesPerRow(pixels)
        let base = CVPixelBufferGetBaseAddress(pixels)!.assumingMemoryBound(to: UInt8.self)
        var counts = [Int](repeating: 0, count: names.count)
        var total = 0
        // The part right of the sidebar, clear of the title bar and corners.
        for y in Swift.stride(from: height / 8, to: height * 15 / 16, by: 4) {
            for x in Swift.stride(from: width * 5 / 18, to: width * 35 / 36, by: 4) {
                let p = base + y * stride + x * 4
                let (b, g, r) = (Int(p[0]), Int(p[1]), Int(p[2]))
                let index: Int
                if r > 180 && g < 90 && b < 90 { index = 0 }
                else if g > 180 && r < 130 && b < 90 { index = 1 }
                else if b > 180 && r < 90 && g < 90 { index = 2 }
                else if r < 40 && g < 40 && b < 40 { index = 3 }
                else if r > 215 && g > 215 && b > 215 { index = 4 }
                else { index = 5 }
                counts[index] += 1
                total += 1
            }
        }
        let fractions = counts.map { Double($0) / Double(total) }
        rows.append(String(format: "%.2f,", ms - start!) + fractions.map { String(format: "%.3f", $0) }.joined(separator: ","))
        let stable = fractions[0...2].contains { $0 > 0.98 }
        if !stable && saved < 30 {
            saved += 1
            let image = CIImage(cvPixelBuffer: pixels)
            try? CIContext().writePNGRepresentation(
                of: image, to: out.appendingPathComponent(String(format: "frame-%.0f.png", ms - start!)),
                format: .BGRA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
        }
    }
}

let recorder = Recorder()

Task {
    do {
        var found: (SCWindow, SCDisplay)?
        for _ in 0..<60 where found == nil {
            let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
            if let window = content.windows.first(where: { $0.owningApplication?.processID == pid && $0.frame.width > 500 }),
               let display = content.displays.first(where: { $0.frame.intersects(window.frame) }) {
                found = (window, display)
            } else {
                try await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        guard let (window, display) = found else { fatalError("no window for pid \(pid)") }
        let config = SCStreamConfiguration()
        config.sourceRect = window.frame.offsetBy(dx: -display.frame.minX, dy: -display.frame.minY)
        config.width = Int(window.frame.width / 2)
        config.height = Int(window.frame.height / 2)
        config.minimumFrameInterval = CMTime(value: 1, timescale: 120)
        config.queueDepth = 8
        config.showsCursor = false
        config.pixelFormat = kCVPixelFormatType_32BGRA
        config.colorSpaceName = CGColorSpace.sRGB
        let stream = SCStream(filter: SCContentFilter(display: display, excludingWindows: []), configuration: config, delegate: nil)
        try stream.addStreamOutput(recorder, type: .screen, sampleHandlerQueue: DispatchQueue(label: "frames"))
        try await stream.startCapture()
        print("capturing window \(window.frame) on display \(display.frame)")
        while kill(pid, 0) == 0 { try await Task.sleep(nanoseconds: 200_000_000) }
        try await stream.stopCapture()
        try recorder.rows.joined(separator: "\n").write(to: out.appendingPathComponent("frames.csv"), atomically: true, encoding: .utf8)
        print("frames: \(recorder.rows.count - 1)")
        exit(0)
    } catch {
        print("capture failed: \(error)")
        exit(1)
    }
}
dispatchMain()
