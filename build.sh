#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SDK="${SDK:-$(xcrun --sdk iphoneos --show-sdk-path)}"
MIN_IOS="${MIN_IOS:-15.0}"
TARGET="arm64-apple-ios${MIN_IOS}"
OUT=build
mkdir -p "$OUT"
xcrun --sdk iphoneos clang -target "$TARGET" -isysroot "$SDK" -O2 -c CSupport/constructor.c -o "$OUT/constructor.o"
xcrun --sdk iphoneos clang -target "$TARGET" -isysroot "$SDK" -O2 -c CSupport/trc.c -o "$OUT/trc.o"
xcrun --sdk iphoneos clang -target "$TARGET" -isysroot "$SDK" -O2 -c CSupport/mse.c -o "$OUT/mse.o"
xcrun --sdk iphoneos clang -target "$TARGET" -isysroot "$SDK" -O2 -fblocks -c CSupport/sgd.c -o "$OUT/sgd.o"
xcrun --sdk iphoneos swiftc \
    -emit-library \
    -module-name Hexiar \
    -target "$TARGET" \
    -sdk "$SDK" \
    -swift-version 5 \
    -O \
    -parse-as-library \
    -import-objc-header Sources/Helpers/ObjCBridge.h \
    -framework UIKit -framework Foundation \
    -Xlinker -install_name -Xlinker "@rpath/Hexiar.dylib" \
    $(find Sources -name '*.swift' | sort) "$OUT/constructor.o" "$OUT/trc.o" "$OUT/mse.o" "$OUT/sgd.o" \
    -o "$OUT/Hexiar.dylib"
codesign -f -s - "$OUT/Hexiar.dylib"
echo "Built: $OUT/Hexiar.dylib"
