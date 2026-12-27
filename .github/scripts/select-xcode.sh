#!/usr/bin/env bash
# Selects the Xcode that the installed ios workload asks for. Used by workflows/apple.yml.
set -eo pipefail

packs="$(dirname "$(dotnet --list-sdks | sed -n '1s/.*\[\(.*\)\].*/\1/p')")/packs"

# A workload holds SDK packs for several iOS versions, previews included, but a reference pack only for the
# one that a plain net10.0-ios builds with. That pack's settings name the Xcode; its own name may not match.
ios="$(ls "$packs" | sed -n 's/^Microsoft\.iOS\.Ref\.net10\.0_//p' | sort -V | tail -n 1)"
props="$(find "$packs/Microsoft.iOS.Sdk.net10.0_$ios" -name Microsoft.iOS.Sdk.Versions.props 2>/dev/null | tail -n 1 || true)"
xcode=""
if [ -n "$props" ]; then
  xcode="$(sed -n 's/.*<_\{0,1\}RecommendedXcodeVersion>\([0-9][0-9.]*\)<.*/\1/p' "$props" | tail -n 1)"
fi

if [ -z "$xcode" ]; then
  echo "::error::Could not tell which Xcode the ios workload needs. Packs: $(ls "$packs" | grep -i '\.ios\.' | tr '\n' ' ' || true)"
  exit 1
fi
if [ ! -d "/Applications/Xcode_$xcode.app" ]; then
  echo "::error::The ios workload (iOS $ios) needs Xcode $xcode, which this image does not have"
  exit 1
fi
echo "::notice::iOS $ios, Xcode $xcode"
sudo xcode-select -s "/Applications/Xcode_$xcode.app"
xcodebuild -version
