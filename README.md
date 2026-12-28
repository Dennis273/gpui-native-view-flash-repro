# GPUI native view flash reproduction

Test code for a one-frame flash on macOS when a GPUI window switches between
its own content and a `NativeView`, or between two native views.

- `test/native_view.rs`: replaces GPUI's `native_view` example; switches on a timer.
- `test/capture.swift`: records composited frames with ScreenCaptureKit and classifies them by color.
- `patches/fix.patch`: the candidate fix, against `zed-industries/gpui` at `65540dc`.
- `.github/workflows/measure.yml`: builds with and without the fix and measures both.

The code in this repository was written by an AI assistant (Claude).
