#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
devices=$(xcrun simctl list devices available --json | python3 -c '
import json, sys

# Prefer the devices with maintained visual references when installed.
references = {((16, 1), "iPhone-14-Pro"), ((17, 5), "iPhone-15-Pro"), ((26, 5), "iPhone-17e")}
groups = [[], [], []]
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(map(int, runtime.rsplit(".iOS-", 1)[1].split("-")))
    for device in devices:
        if version[0] >= 16 and "iPhone" in device.get("deviceTypeIdentifier", ""):
            group = 0 if version[0] == 16 else 1 if version[0] < 26 else 2
            model = device["deviceTypeIdentifier"].split(".")[-1]
            groups[group].append(((version, model) in references, device["state"] == "Booted", version, device["udid"]))
for group, name in zip(groups, ("16.x", "17–25", "26+")):
    if not group:
        sys.exit(f"Install an available iPhone simulator with iOS {name}.")
    print(max(group)[-1])
')
destinations=()
while IFS= read -r device; do
    destinations+=(-destination "platform=iOS Simulator,id=$device")
done <<< "$devices"
case "${1:-}" in
    "") set -- -only-testing:SpotlightUITests/LessonFlowTests ;;
    --all) shift ;;
    *) echo "Usage: $0 [--all]" >&2; exit 2 ;;
esac
xcodegen generate -s project.yml
xcodebuild test -project SpotlightExample.xcodeproj -scheme SpotlightExample \
    "${destinations[@]}" -parallel-testing-enabled NO -maximum-concurrent-test-simulator-destinations 1 \
    "$@"
