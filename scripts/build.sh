#!/bin/bash
# Builds the test app unpatched and with each patch into <bin-dir>. Run from a
# clean GPUI checkout: build.sh <this-repository> <bin-dir>
# CARGO_FEATURES=gpui_platform/runtime_shaders builds without Xcode's Metal toolchain.
set -euo pipefail
repo=$1
bin=$2
mkdir -p "$bin"
cp "$repo/test/native_view.rs" crates/gpui/examples/native_view.rs

build() {
  local name=$1
  if [[ $name != base ]]; then git apply "$repo/patches/$name.patch"; fi
  cp crates/gpui_platform_macos/src/window.rs "$bin.window.rs"
  python3 "$repo/scripts/instrument.py"
  cargo build --release -p gpui --example native_view ${CARGO_FEATURES:+--features "$CARGO_FEATURES"}
  cp target/release/examples/native_view "$bin/$name"
  mv "$bin.window.rs" crates/gpui_platform_macos/src/window.rs
  if [[ $name != base ]]; then git apply -R "$repo/patches/$name.patch"; fi
}

build base
build transaction
build fix
git apply "$repo/patches/fix.patch"
