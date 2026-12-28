"""Times every `MacWindow::draw`, for both builds. Run from the GPUI checkout."""
path = "crates/gpui_platform_macos/src/window.rs"
source = open(path).read()
signature = "fn draw(&self, scene: &gpui::Scene) -> gpui::DrawOutcome {\n"
assert source.count(signature) == 1
source = source.replace(signature, signature + "        let _timer = DrawTimer::new(scene);\n")
source += """
struct DrawTimer(std::time::Instant, bool);

impl DrawTimer {
    fn new(scene: &gpui::Scene) -> Self {
        static SHOWN: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);
        let shown = scene.native_views.iter().fold(0u64, |hash, view| {
            use std::hash::{BuildHasher, BuildHasherDefault, DefaultHasher};
            hash ^ BuildHasherDefault::<DefaultHasher>::default().hash_one(view.id)
        });
        let changed = SHOWN.swap(shown, std::sync::atomic::Ordering::Relaxed) != shown;
        Self(std::time::Instant::now(), changed)
    }
}

impl Drop for DrawTimer {
    fn drop(&mut self) {
        eprintln!("draw changed={} us={}", self.1, self.0.elapsed().as_micros());
    }
}
"""
open(path, "w").write(source)
