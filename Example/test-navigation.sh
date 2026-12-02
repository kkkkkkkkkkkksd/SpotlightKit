#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
devices=$(xcrun simctl list devices available --json | python3 -c '
import json, sys

groups = [[], []]
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(map(int, runtime.rsplit(".iOS-", 1)[1].split("-")))
    for device in devices:
        if version[0] >= 17 and "iPhone" in device.get("deviceTypeIdentifier", ""):
            groups[version[0] >= 26].append((device["state"] == "Booted", version, device["udid"]))
for group, name in zip(groups, ("17–18", "26+")):
    if not group:
        sys.exit(f"Install an available iPhone simulator with iOS {name}.")
    print(max(group)[2])
')
destinations=()
while IFS= read -r device; do
    destinations+=(-destination "platform=iOS Simulator,id=$device")
done <<< "$devices"
xcodegen generate -s project.yml
xcodebuild test -project SpotlightExample.xcodeproj -scheme SpotlightExample \
    "${destinations[@]}" -parallel-testing-enabled NO -maximum-concurrent-test-simulator-destinations 1 \
    -only-testing:SpotlightUITests/LessonFlowTests
