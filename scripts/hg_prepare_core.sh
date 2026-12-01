#!/bin/sh
set -eu

scripts_dir="$(CDPATH= cd "$(dirname "$0")" && pwd)"
ios="$scripts_dir/../submodules/telegram-ios"
patch="$scripts_dir/helppogram-core.patch"

sh "$scripts_dir/prepare-telegram-ios.sh"

if git -C "$ios" apply --reverse --check "$patch" 2>/dev/null; then
    exit 0
fi

git -C "$ios" apply --whitespace=nowarn "$patch"
