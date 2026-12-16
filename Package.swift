// swift-tools-version: 6.0
// Objective-S — the Objective-C layer for the post-Swift Apple SDK.

import PackageDescription

let package = Package(
    name: "Objective-S",
    platforms: [
        .macOS(.v10_15),
        .iOS(.v15),
    ],
    products: [
        .library(name: "ObjectiveS", targets: ["ObjectiveS"]),
        .executable(name: "ObjCDemo", targets: ["ObjCDemo"]),
    ],
    targets: [
        .target(name: "ObjectiveS"),
        .executableTarget(
            name: "ObjCDemo",
            dependencies: ["ObjectiveS"],
            path: "Examples/ObjCDemo"
        ),
        .testTarget(name: "ObjectiveSTests", dependencies: ["ObjectiveS"]),
        .testTarget(name: "ObjCConsumerTests", dependencies: ["ObjectiveS"]),
    ],
    swiftLanguageModes: [.v6]
)
