// The same recording from inside the test app, which may capture its own window
// without the Screen Recording permission.
import AppKit
import ScreenCaptureKit

nonisolated(unsafe) var recording: (SCStream, Recorder)?

@_cdecl("start_capture")
public func startCapture(_ path: UnsafePointer<CChar>) {
    let recorder = Recorder(out: URL(fileURLWithPath: String(cString: path)))
    // The app isn't active, and a panel hides itself then unless told not to.
    for window in NSApplication.shared.windows where window.isVisible {
        (window as? NSPanel)?.hidesOnDeactivate = false
        window.orderFrontRegardless()
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { record(recorder) }
}

@MainActor
func record(_ recorder: Recorder) {
    SCShareableContent.getCurrentProcessShareableContent { content, error in
      DispatchQueue.main.async {
        let ids = Set(NSApplication.shared.windows.filter(\.isVisible).map { CGWindowID($0.windowNumber) })
        guard let window = content?.windows.first(where: { ids.contains($0.windowID) && $0.frame.width > 500 }) else {
            print("no window to capture: \(String(describing: error))")
            exit(1)
        }
        let stream = SCStream(
            filter: SCContentFilter(desktopIndependentWindow: window),
            configuration: recorder.configuration(width: window.frame.width, height: window.frame.height),
            delegate: nil)
        try! stream.addStreamOutput(recorder, type: .screen, sampleHandlerQueue: DispatchQueue(label: "frames"))
        recording = (stream, recorder)
        stream.startCapture { error in
            if let error { print("capture failed: \(error)"); exit(1) }
        }
      }
    }
}

@_cdecl("stop_capture")
public func stopCapture() {
    guard let (stream, recorder) = recording else { return }
    let done = DispatchSemaphore(value: 0)
    stream.stopCapture { _ in done.signal() }
    _ = done.wait(timeout: .now() + 5)
    try? recorder.write()
}
