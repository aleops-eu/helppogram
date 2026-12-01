// swift-tools-version:5.5

import PackageDescription

let package = Package(
    name: "SGSettings",
    platforms: [.macOS(.v10_13)],
    products: [
        .library(name: "SGSettings", targets: ["SGSettings"]),
    ],
    dependencies: [
        .package(name: "SSignalKit", path: "../../submodules/telegram-ios/submodules/SSignalKit"),
        .package(name: "Localization", path: "../Localization"),
    ],
    targets: [
        .target(
            name: "SGSettings",
            dependencies: [
                .product(name: "SwiftSignalKit", package: "SSignalKit", condition: nil),
                .product(name: "Localization", package: "Localization", condition: nil),
            ],
            path: "Sources/SGSettings"),
    ]
)
