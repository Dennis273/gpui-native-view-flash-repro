#!/bin/bash
# Measures on a Mac in use, without the Screen Recording permission: each binary
# records its own window. Stops as soon as someone touches the machine.
# measure-local.sh <binaries-dir> <results-dir> <capture-library>
set -euo pipefail
idle_seconds() {
  ioreg -c IOHIDSystem -r -d 1 | awk '/HIDIdleTime/ {printf "%d", $NF / 1000000000}'
}
for binary in "$1"/*; do
  build=$(basename "$binary")
  for scenario in toggle swap; do
    for background in none set; do
      if (($(idle_seconds) < 120)); then
        echo "someone is using the machine; stopping before $build-$scenario-$background"
        exit 2
      fi
      run="$2/$build-$scenario-$background"
      mkdir -p "$run"
      SCENARIO=$scenario BACKGROUND=$background CAPTURE_LIBRARY="$3" CAPTURE_OUT="$run" \
        "$binary" >"$run/app.log" 2>&1
      echo "done $build-$scenario-$background"
    done
  done
done
