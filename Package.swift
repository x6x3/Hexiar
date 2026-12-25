// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Hexiar",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "Hexiar", type: .dynamic, targets: ["Hexiar"])
    ],
    targets: [
        .target(name: "CSupport", path: "CSupport"),
        .target(
            name: "Hexiar",
            dependencies: ["CSupport"],
            path: "Sources",
            exclude: ["Helpers/ObjCBridge.h", "Helpers/CxBr.h", "Helpers/VaBr.h"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
