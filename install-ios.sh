#!/usr/bin/env bash
set -euo pipefail

# XUANYIN — install a signed IPA on a connected iPhone
# Usage: ./install-ios.sh [device-udid]

ROOT="$(cd "$(dirname "$0")" && pwd)"
IPA="${1:-}"
[ -n "$IPA" ] && [ -f "$IPA" ] || IPA="$ROOT/dist/XUANYIN-signed.ipa"

[ -f "$IPA" ] || { echo "IPA not found: $IPA"; exit 1; }

DEVICE="${2:-}"
if [ -z "$DEVICE" ]; then
  echo "==> Looking for a connected iPhone ..."
  DEVICE=$(xcrun devicectl list devices 2>/dev/null \
    | grep -viE "simulated|Watch|^Name|^---" \
    | grep -oE '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' \
    | head -1 || true)
fi

if [ -z "$DEVICE" ]; then
  echo "No iPhone detected."
  echo "Connect the device with a cable, tap Trust, then re-run this script."
  exit 1
fi

echo "==> Target device: $DEVICE"
echo "==> Installing $IPA"
xcrun devicectl device install app --device "$DEVICE" "$IPA"

echo "==> Done. If iOS reports an untrusted developer, open"
echo "    Settings > General > VPN & Device Management and trust your certificate."
