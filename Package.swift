// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "PhotoMove",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "PhotoMove", targets: ["PhotoMove"]),
        .library(name: "PhotoMoveCore", targets: ["PhotoMoveCore"]),
    ],
    targets: [
        .target(name: "PhotoMoveCore"),
        .executableTarget(
            name: "PhotoMove",
            dependencies: ["PhotoMoveCore"]
        ),
        .executableTarget(
            name: "PhotoMoveHarness",
            dependencies: ["PhotoMoveCore"]
        ),
    ]
)
