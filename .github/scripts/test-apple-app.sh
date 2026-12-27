#!/usr/bin/env bash
# Builds one app of the generated project and starts it twice in a simulator. Used by workflows/apple.yml.
# Usage: test-apple-app.sh <iOS|iPadOS> <regular expression for the simulator's name>
# Errors are repeated as annotations: those are readable without signing in, unlike the log.
set -eo pipefail
app="$1"
export DEVICE="$2"
mkdir -p results

if ! dotnet build "XplatTest/src/XplatTest.$app" -c Debug 2>&1 | tee "results/$app-build.log"; then
  grep -E '(^|[: ])error( [A-Z]+[0-9]+)? ?:' "results/$app-build.log" | sed 's/ \[[^[]*\]$//' | sort -u | head -n 8 | sed 's/^ */::error::/' || true
  exit 1
fi

# The first matching device of the newest iOS version that has one.
udid="$(xcrun simctl list devices available --json | python3 -c '
import json, os, re, sys
found = [([int(n) for n in re.findall(r"\d+", runtime)], d["udid"], d["name"])
         for runtime, devices in json.load(sys.stdin)["devices"].items() if ".iOS-" in runtime
         for d in devices if re.search(os.environ["DEVICE"], d["name"])]
if not found: sys.exit("No simulator found")
newest = max(version for version, _, _ in found)
udid, name = next((u, n) for version, u, n in found if version == newest)
print(name, newest, file=sys.stderr)
print(udid)
')" || { echo "::error::$app: no simulator found for $DEVICE"; exit 1; }
xcrun simctl boot "$udid"
xcrun simctl bootstatus "$udid" -b

bundle="$(find "XplatTest/src/XplatTest.$app/bin/Debug" -type d -name '*.app' -path '*iossimulator*' | head -n 1)"
test -n "$bundle" || { echo "::error::$app: no simulator app was built"; exit 1; }
id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$bundle/Info.plist")"
xcrun simctl install "$udid" "$bundle" || { echo "::error::$app: the simulator refused to install it"; exit 1; }

# Started twice: a first start, then again after being closed.
for n in 1 2; do
  out="$PWD/results/$app-$n"
  launched="$(xcrun simctl launch --stdout="$out.out.txt" --stderr="$out.err.txt" "$udid" "$id")" ||
    { echo "::error::$app: start $n failed"; exit 1; }
  echo "$launched"
  sleep 15
  xcrun simctl io "$udid" screenshot "$out.png"
  if ! kill -0 "${launched##*: }"; then
    echo "::error::$app stopped by itself after start $n. $(tail -n 5 "$out.err.txt" | tr '\n' ' ' || true)"
    exit 1
  fi
  xcrun simctl terminate "$udid" "$id"
  sleep 2
done
xcrun simctl shutdown "$udid"
echo "::notice::$app started twice and kept running"
