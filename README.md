# GPUI native view flash reproduction

On macOS, hiding a `NativeView` (switching from a `WKWebView` to plain GPUI
content) can show one black frame. This repository reproduces and measures it,
against `zed-industries/gpui` at `65540dc`.

The code and text here were written by an AI assistant (Claude).

## Results

Black frames on leaving a web view, out of 50, without / with `set_background`:

| build | [Mac Studio](results/mac-studio.md), macOS 27.0 | [MacBook Air M2](results/macbook-air.md), macOS 27.3.1 |
|---|---|---|
| unpatched | 11 / 14 | 49 / 50 |
| `patches/transaction.patch` | 30 / 35 | 50 / 29 |
| `patches/delay.patch` | 0 / 0 | 0 / 0 |
| `patches/fix.patch` | not run | 0 / 0 |

The `fix.patch` runs were a second round on the MacBook Air, with the unpatched
build at 50 / 48.

![A black frame on leaving the web view](results/black-frame-on-leaving.png)

## Cause

The view is hidden before the Metal frame that no longer has its opening is on
screen. The old frame's opening then shows the window background, which the same
draw has set back to black.

- Not hiding the view, or hiding it on the next run loop turn or later, removed the black frames.
- Keeping the background color removed them too; what shows is then that color.
- Keeping the Metal layer non-opaque did not.
- Presenting the frame with a transaction did not.

## The fix

`patches/fix.patch` hides such a view once Metal reports the new frame as
presented. A view replaced by another over the same area is still hidden at once.
Only 60 Hz displays were tested.

`patches/delay.patch` is an earlier version, which hid the view 34 ms after the
GPU finished the new frame. On a GitHub-hosted macos-26 runner it showed black
for about 300 ms on many switches into a web view (11 to 36 of 50). `fix.patch`
did so once in 100. See [results/github-macos-26.md](results/github-macos-26.md).

## Running it

- `scripts/build.sh <this repository> <bin dir>`, from a clean GPUI checkout.
- `scripts/measure-local.sh <bin dir> <results dir> <libcapture.dylib>` on a Mac
  in use. The app records its own window, which needs no permission. Build the
  library with `swiftc -O -emit-library -o libcapture.dylib test/inprocess.swift test/recorder.swift`.
- `python3 scripts/analyze.py <results dir>`.

The GitHub Actions workflow runs the same builds on hosted runners. Their
virtual display stops updating for frames presented with a transaction, so its
`transaction` results mean nothing. Its other timing differs from hardware too.
