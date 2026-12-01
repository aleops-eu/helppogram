#!/bin/sh
set -eu
SRC="${TELEGRAM_APP_CREDENTIALS:-$HOME/.config/telegram_app_credentials}"
DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$DIR/packages/ApiCredentials/Sources/ApiCredentials/SGLocalCredentials.swift"
if [ ! -f "$SRC" ]; then
    echo "credentials file not found: $SRC" >&2
    exit 1
fi
API_ID="$(sed -n 's/^api_id=//p' "$SRC" | tr -d '[:space:]')"
API_HASH="$(sed -n 's/^api_hash=//p' "$SRC" | tr -d '[:space:]')"
case "$API_ID" in ''|*[!0-9]*) echo "invalid api_id in $SRC" >&2; exit 1;; esac
case "$API_HASH" in ''|*[!0-9a-fA-F]*) echo "invalid api_hash in $SRC" >&2; exit 1;; esac
TMP="$OUT.tmp"
cat > "$TMP" <<SWIFT
enum SGLocalCredentials {
    static let apiId: Int32 = $API_ID
    static let apiHash: String = "$API_HASH"
}
SWIFT
if [ -f "$OUT" ] && cmp -s "$TMP" "$OUT"; then
    rm "$TMP"
else
    mv "$TMP" "$OUT"
fi
echo "wrote $OUT"
