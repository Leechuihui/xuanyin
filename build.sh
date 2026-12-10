#!/usr/bin/env bash
set -euo pipefail

# XUANYIN — build script
# Usage: ./build.sh [android|ios|all]

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

TARGET="${1:-all}"

export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
export JAVA_HOME="${JAVA_HOME:-$(/usr/libexec/java_home -v 21 2>/dev/null || echo "")}"
[ -n "$JAVA_HOME" ] && export PATH="$JAVA_HOME/bin:$PATH"

mkdir -p dist

build_android() {
  echo "==> Building Android (debug + release)"
  ( cd android && ./gradlew assembleDebug assembleRelease bundleRelease --no-daemon )
  cp android/app/build/outputs/apk/debug/app-debug.apk        dist/XUANYIN-debug.apk
  cp android/app/build/outputs/apk/release/app-release.apk    dist/XUANYIN-release.apk
  cp android/app/build/outputs/bundle/release/app-release.aab dist/XUANYIN-release.aab
  echo "==> Android artifacts written to dist/"
}

build_ios() {
  echo "==> Building iOS (Release, unsigned)"
  ( cd ios/App && pod install )
  xcodebuild -workspace ios/App/App.xcworkspace -scheme App \
    -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
    -derivedDataPath /tmp/xuanyin-rel \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build

  rm -rf /tmp/ipa && mkdir -p /tmp/ipa/Payload
  cp -R /tmp/xuanyin-rel/Build/Products/Release-iphoneos/App.app /tmp/ipa/Payload/
  ( cd /tmp/ipa && zip -qry "$ROOT/dist/XUANYIN-unsigned.ipa" Payload )
  echo "==> iOS artifact written to dist/XUANYIN-unsigned.ipa"
}

case "$TARGET" in
  android) build_android ;;
  ios)     build_ios ;;
  all)     build_android; build_ios ;;
  *) echo "Usage: $0 [android|ios|all]"; exit 1 ;;
esac

echo "==> Done"
ls -lh dist/
