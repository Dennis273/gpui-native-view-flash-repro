#!/bin/bash
# measure.sh <dir-with-base-and-fixed-binaries> <results-dir> <capture-binary>
set -euo pipefail
for binary in "$1"/*; do
  build=$(basename "$binary")
  for scenario in toggle swap; do
    for background in none set; do
      run="$2/$build-$scenario-$background"
      mkdir -p "$run"
      SCENARIO=$scenario BACKGROUND=$background "$1/$build" >"$run/app.log" 2>&1 &
      app=$!
      "$3" "$app" "$run"
      wait "$app"
    done
  done
done
