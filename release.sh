#!/bin/zsh
# Builds a universal (Apple silicon + Intel) Clipboard.app and zips it for a GitHub release.
set -e
cd "$(dirname "$0")"
./build.sh
swift build -c release -j 2 --triple arm64-apple-macosx14.0
swift build -c release -j 2 --triple x86_64-apple-macosx14.0
lipo -create -output build/Clipboard.app/Contents/MacOS/Clipboard \
    .build/arm64-apple-macosx/release/Clipboard \
    .build/x86_64-apple-macosx/release/Clipboard
codesign --force --sign - build/Clipboard.app
rm -f build/Clipboard.zip
ditto -c -k --keepParent build/Clipboard.app build/Clipboard.zip
echo "OK: build/Clipboard.zip"
