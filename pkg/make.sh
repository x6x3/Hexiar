#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
VER=$(sed -n 's/^Version: //p' pkg/control)
mkdir -p out
one() {
  xcrun clang -target $1-apple-ios15.0 -isysroot "$SDK" -O2 -fobjc-arc -c pkg/load.m -o out/$1.o
  xcrun clang -target $1-apple-ios15.0 -isysroot "$SDK" -O2 -c CSupport/trc.c -o out/$1t.o
  xcrun clang -target $1-apple-ios15.0 -isysroot "$SDK" -O2 -c CSupport/mse.c -o out/$1m.o
  xcrun clang -target $1-apple-ios15.0 -isysroot "$SDK" -O2 -fblocks -c CSupport/sgd.c -o out/$1g.o
  xcrun swiftc -emit-library -module-name Hexiar -target $1-apple-ios15.0 -sdk "$SDK" -swift-version 5 -O -parse-as-library \
    -import-objc-header Sources/Helpers/ObjCBridge.h -framework UIKit -framework Foundation -Xlinker -install_name -Xlinker @rpath/Hexiar.dylib \
    $(find Sources -name '*.swift' | sort) out/$1.o out/$1t.o out/$1m.o out/$1g.o -o out/$1.dylib
}
one arm64 & A=$!
one arm64e & B=$!
wait $A; wait $B
lipo -create out/arm64.dylib out/arm64e.dylib -output out/Hexiar.dylib
strip -x out/Hexiar.dylib
ldid -S out/Hexiar.dylib
deb() {
  dir=out/$1; lib=$dir$2/Library/MobileSubstrate/DynamicLibraries
  mkdir -p "$lib" "$dir/DEBIAN"
  cp out/Hexiar.dylib pkg/Hexiar.plist "$lib"
  chmod 755 "$lib/Hexiar.dylib"; chmod 644 "$lib/Hexiar.plist"
  sed "s/ARC/$1/" pkg/control > "$dir/DEBIAN/control"
  dpkg-deb -Zgzip --root-owner-group -b "$dir" "out/Hexiar_${VER}_$1.deb"
}
deb iphoneos-arm ""
deb iphoneos-arm64 /var/jb
deb iphoneos-arm64e ""
