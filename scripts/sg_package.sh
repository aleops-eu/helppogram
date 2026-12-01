#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED="${DERIVED:-$HOME/Downloads/telegram-macos-dd}"
OUT="${OUT:-$HOME/Downloads/Swiftgram.app}"
IDENTITY="${IDENTITY:-Developer ID Application: ALeOps (J33Z27T8GK)}"
SRC="$DERIVED/Build/Products/Release/Telegram.app"

[ -x "$SRC/Contents/MacOS/Telegram" ] || { echo "no build at $SRC" >&2; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

sanitize() {
    /usr/bin/python3 - "$1" "$2" <<'EOF'
import plistlib, sys
with open(sys.argv[1], 'rb') as f:
    d = plistlib.load(f)
for k in list(d):
    if k.startswith('com.apple.developer.') or k in ('keychain-access-groups', 'aps-environment'):
        del d[k]
with open(sys.argv[2], 'wb') as f:
    plistlib.dump(d, f)
EOF
}

sanitize "$ROOT/Telegram-Mac/Telegram-Sandbox.entitlements" "$WORK/app.plist"
sanitize "$ROOT/Telegram-Mac/WidgetEngineService/WidgetEngineService.entitlements" "$WORK/widget.plist"

rm -rf "$OUT"
ditto "$SRC" "$OUT"
rm -rf "$OUT/Contents/PlugIns" "$OUT/Contents/Frameworks/Sparkle.framework" "$OUT/Contents/Resources/WalletUI_WalletUI.bundle"

/usr/libexec/PlistBuddy -c "Set :CFBundleName Swiftgram" "$OUT/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName Swiftgram" "$OUT/Contents/Info.plist" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string Swiftgram" "$OUT/Contents/Info.plist"

while IFS= read -r -d '' bin; do
    if [ -z "${NOSTRIP:-}" ] && file "$bin" | grep -q "Mach-O"; then
        lipo "$bin" -thin arm64 -output "$bin.thin" 2>/dev/null && mv "$bin.thin" "$bin" || true
        strip -x "$bin" 2>/dev/null || true
    fi
done < <(find "$OUT/Contents/Frameworks" -type f -print0)

for bin in $([ -n "${NOSTRIP:-}" ] || echo "$OUT/Contents/MacOS/Telegram" "$OUT"/Contents/XPCServices/*.xpc/Contents/MacOS/*); do
    strip -x "$bin"
done

while IFS= read -r -d '' item; do
    codesign --force --timestamp --options runtime --sign "$IDENTITY" "$item"
done < <(find "$OUT/Contents/Frameworks" -maxdepth 1 \( -name "*.dylib" -o -name "*.framework" \) -print0)

for xpc in "$OUT"/Contents/XPCServices/*.xpc; do
    codesign --force --timestamp --options runtime --entitlements "$WORK/widget.plist" --sign "$IDENTITY" "$xpc"
done

codesign --force --timestamp --options runtime --entitlements "$WORK/app.plist" --sign "$IDENTITY" "$OUT"
codesign --verify --deep --strict "$OUT"
du -sh "$OUT"
