"""Edits the GPUI checkout into a control or an alternative fix. Run from the checkout."""
import sys

path = "crates/gpui_platform_macos/src/window.rs"
source = open(path).read()


def replace(old, new):
    global source
    assert source.count(old) == 1, old
    source = source.replace(old, new)


restore = """        this.renderer
            .set_presents_with_transaction(presented_with_transaction);
        drop(this);
        native_views::apply_layout(&self.0, native_view_layout);
"""

match sys.argv[1]:
    # Unpatched, but every frame is presented with a transaction.
    case "always":
        replace(
            "        let mut this = self.0.lock();\n        let acquired = if let Some(view_link)",
            "        let mut this = self.0.lock();\n        this.renderer.set_presents_with_transaction(true);\n        let acquired = if let Some(view_link)",
        )
    # Patched, but the switch stays on until a draw that changes no visibility.
    case "deferred":
        replace(
            "        if native_view_layout.changes_visibility() {\n            this.renderer.set_presents_with_transaction(true);\n        }\n",
            "        this.renderer\n            .set_presents_with_transaction(native_view_layout.changes_visibility());\n",
        )
        replace(restore, "        drop(this);\n        native_views::apply_layout(&self.0, native_view_layout);\n")
    # Patched, but the switch goes back only after the transaction is committed.
    case "flush":
        replace(
            restore,
            """        drop(this);
        let syncs = native_view_layout.changes_visibility();
        native_views::apply_layout(&self.0, native_view_layout);
        if syncs {
            let _: () =
                unsafe { objc2::msg_send![objc2::class!(CATransaction), flush] };
        }
        self.0
            .lock()
            .renderer
            .set_presents_with_transaction(presented_with_transaction);
""",
        )

open(path, "w").write(source)
