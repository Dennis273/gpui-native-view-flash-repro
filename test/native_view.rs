//! Switches between plain GPUI content and `WKWebView`s on a timer, with every
//! state a solid color, so that any other color on screen is a flash.
//!
//! Replaces `crates/gpui/examples/native_view.rs` for the measurement.
//!
//! - `SCENARIO=toggle`: GPUI page (green) <-> web view A (red)
//! - `SCENARIO=swap`: web view A (red) <-> web view B (blue), same place
//! - `BACKGROUND=set`: each web view also calls `set_background` with its color

#[cfg(target_os = "macos")]
mod example {
    use gpui::{
        App, Bounds, Context, NativeView, TaskExt as _, Window, WindowBounds, WindowOptions, div, point,
        prelude::*, px, rgb, size, WindowKind,
    };
    use objc2::{
        class, msg_send,
        rc::{Allocated, Retained},
        runtime::AnyObject,
    };
    use std::{
        ffi::{CStr, CString, c_char, c_void},
        ptr::{self, NonNull},
        time::Duration,
    };

    #[link(name = "WebKit", kind = "framework")]
    unsafe extern "C" {}

    const RED_PAGE: &CStr = c"<body style='margin:0;background:#ff0000'></body>";
    const BLUE_PAGE: &CStr = c"<body style='margin:0;background:#0000ff'></body>";

    #[derive(Clone, Copy, PartialEq)]
    enum Shown {
        Gpui,
        A,
        B,
    }

    struct Example {
        a: NativeView,
        b: NativeView,
        shown: Shown,
    }

    fn web_view(
        page: &CStr,
        color: u32,
        set_background: bool,
        window: &mut Window,
        cx: &mut Context<Example>,
    ) -> NativeView {
        // SAFETY: `WKWebView` is a view class in the linked WebKit framework,
        // windows are opened on the main thread, and the strings are valid.
        let (native_view, _web_view) = unsafe {
            let web_view: Allocated<AnyObject> = msg_send![class!(WKWebView), alloc];
            let web_view: Retained<AnyObject> = msg_send![web_view, init];
            let no: Retained<AnyObject> =
                msg_send![class!(NSNumber), numberWithBool: false];
            let _: () = msg_send![
                &*web_view,
                setValue: &*no,
                forKey: &*ns_string(c"drawsBackground")
            ];
            let _: *mut AnyObject = msg_send![
                &*web_view,
                loadHTMLString: &*ns_string(page),
                baseURL: ptr::null::<AnyObject>()
            ];
            let native_view = NativeView::new(NonNull::from(&*web_view).cast(), window, cx)
                .expect("macOS windows composite native views");
            (native_view, web_view)
        };
        if set_background {
            native_view.set_background(rgb(color), cx);
        }
        native_view
    }

    fn ns_string(text: &CStr) -> Retained<AnyObject> {
        let text: *const c_char = text.as_ptr();
        // SAFETY: `text` is a valid, nul-terminated UTF-8 string.
        unsafe { msg_send![class!(NSString), stringWithUTF8String: text] }
    }

    impl Render for Example {
        fn render(&mut self, _: &mut Window, _: &mut Context<Self>) -> impl IntoElement {
            div()
                .size_full()
                .flex()
                .child(div().flex_none().w(px(200.)).h_full().bg(rgb(0xffff00)))
                .child(
                    div()
                        .flex_1()
                        .h_full()
                        .map(|this| match self.shown {
                            Shown::Gpui => this.bg(rgb(0x00ff00)),
                            Shown::A => this.child(self.a.clone()),
                            Shown::B => this.child(self.b.clone()),
                        }),
                )
        }
    }

    /// Loads `inprocess.swift`, built as a library, and starts recording.
    /// Returns what stops it.
    fn start_capture() -> Option<extern "C" fn()> {
        unsafe extern "C" {
            fn dlopen(path: *const c_char, mode: i32) -> *mut c_void;
            fn dlsym(handle: *mut c_void, name: *const c_char) -> *mut c_void;
        }
        let library = CString::new(std::env::var("CAPTURE_LIBRARY").ok()?).ok()?;
        let out = CString::new(std::env::var("CAPTURE_OUT").ok()?).ok()?;
        // SAFETY: The library defines both functions with these signatures.
        unsafe {
            let handle = dlopen(library.as_ptr(), 2);
            assert!(!handle.is_null(), "failed to load the capture library");
            let start: extern "C" fn(*const c_char) =
                std::mem::transmute(dlsym(handle, c"start_capture".as_ptr()));
            let stop: extern "C" fn() =
                std::mem::transmute(dlsym(handle, c"stop_capture".as_ptr()));
            start(out.as_ptr());
            Some(stop)
        }
    }

    pub(super) fn run() {
        // On a machine someone uses, the window must not take focus, and has to
        // stay uncovered without being activated.
        let in_process = std::env::var_os("CAPTURE_LIBRARY").is_some();
        let swap = std::env::var("SCENARIO").is_ok_and(|value| value == "swap");
        let set_background = std::env::var("BACKGROUND").is_ok_and(|value| value == "set");
        gpui_platform::application().run(move |cx: &mut App| {
            let options = WindowOptions {
                window_bounds: Some(WindowBounds::Windowed(Bounds::new(
                    point(px(80.), px(100.)),
                    size(px(900.), px(600.)),
                ))),
                focus: !in_process,
                kind: if in_process {
                    WindowKind::Floating
                } else {
                    WindowKind::Normal
                },
                ..Default::default()
            };
            cx.open_window(options, move |window, cx| {
                cx.new(|cx| {
                    let a = web_view(RED_PAGE, 0xff0000, set_background, window, cx);
                    let b = web_view(BLUE_PAGE, 0x0000ff, set_background, window, cx);
                    let first = if swap { Shown::A } else { Shown::Gpui };
                    let second = if swap { Shown::B } else { Shown::A };
                    cx.spawn(async move |this, cx| {
                        cx.background_executor()
                            .timer(Duration::from_secs(2))
                            .await;
                        let stop_capture = start_capture();
                        // Time for the pages to load and the capture to start.
                        cx.background_executor()
                            .timer(Duration::from_secs(6))
                            .await;
                        let hold = std::env::var("HOLD_MS")
                            .ok()
                            .and_then(|value| value.parse().ok())
                            .unwrap_or(400);
                        for switch in 0..100 {
                            let shown = if switch % 2 == 0 { second } else { first };
                            let updated = this.update(cx, |this: &mut Example, cx| {
                                this.shown = shown;
                                cx.notify();
                            });
                            if updated.is_err() {
                                break;
                            }
                            cx.background_executor()
                                .timer(Duration::from_millis(hold))
                                .await;
                        }
                        // Time for the last state to be recorded.
                        cx.background_executor()
                            .timer(Duration::from_millis(500))
                            .await;
                        if let Some(stop_capture) = stop_capture {
                            stop_capture();
                        }
                        cx.update(|cx| cx.quit());
                    })
                    .detach();
                    Example { a, b, shown: first }
                })
            })
            .detach_and_log_err(cx);
            if !in_process {
                cx.activate(true);
            }
        });
    }
}

#[cfg(target_os = "macos")]
fn main() {
    example::run();
}

#[cfg(not(target_os = "macos"))]
fn main() {
    eprintln!("Native views are only composited on macOS.");
}
