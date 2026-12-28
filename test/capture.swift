// Records what the screen shows inside another process's window. Needs the
// Screen Recording permission.
// Usage: capture <pid> <output-dir>
import AppKit
import ScreenCaptureKit

@main
struct Capture {
    static func main() {
        let pid = pid_t(CommandLine.arguments[1])!
        let recorder = Recorder(out: URL(fileURLWithPath: CommandLine.arguments[2]))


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
        let config = recorder.configuration(width: window.frame.width, height: window.frame.height)
        config.sourceRect = window.frame.offsetBy(dx: -display.frame.minX, dy: -display.frame.minY)
        let stream = SCStream(filter: SCContentFilter(display: display, excludingWindows: []), configuration: config, delegate: nil)
        try stream.addStreamOutput(recorder, type: .screen, sampleHandlerQueue: DispatchQueue(label: "frames"))
        try await stream.startCapture()
        print("capturing window \(window.frame) on display \(display.frame)")
        while kill(pid, 0) == 0 { try await Task.sleep(nanoseconds: 200_000_000) }
        try await stream.stopCapture()
        try recorder.write()
        exit(0)
    } catch {
        print("capture failed: \(error)")
        exit(1)
    }
}
        dispatchMain()
    }
}
