#!/bin/bash
set -euo pipefail
app=${1:?Pass the simulator Vitals.app path}
bundle=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$app/Info.plist")
device=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
phones = [(tuple(map(int, runtime.split("iOS-")[-1].split("-"))), d["name"], d["udid"])
          for runtime, group in devices.items() if ".iOS-" in runtime
          for d in group if d["name"].startswith("iPhone ") and "Pro Max" in d["name"]]
if not phones: sys.exit("Install an iOS simulator runtime with an iPhone Pro Max device")
# Prefer iOS 18 on Intel if available. Otherwise use the newest installed runtime.
print(max([p for p in phones if p[0][0] == 18] or phones)[2])')
# Use a disposable clone so captures never change an existing simulator.
id=$(xcrun simctl clone "$device" "Vitals-Capture-$$")
trap 'xcrun simctl shutdown "$id" || true; xcrun simctl delete "$id"' EXIT
xcrun simctl bootstatus "$id" -b
xcrun simctl install "$id" "$app"
container=$(xcrun simctl get_app_container "$id" "$bundle" data)
mkdir -p docs/screenshots
for screen in dashboard guide; do
  marker="$container/tmp/vitals-$screen.ready"
  rm -f "$marker"
  result=$(xcrun simctl launch --terminate-running-process "$id" "$bundle" --vitals-preview "$screen")
  pid=${result##*: }
  for attempt in {1..90}; do
    if [[ -s "$marker" ]]; then break; fi
    kill -0 "$pid"
    sleep 1
  done
  if [[ ! -s "$marker" ]]; then
    echo "Timed out waiting for the $screen view" >&2
    exit 1
  fi
  # Let the SwiftUI transition finish after onAppear.
  sleep 5
  kill -0 "$pid"
  xcrun simctl io "$id" screenshot "docs/screenshots/$screen.png"
done
