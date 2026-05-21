// swift-tools-version: 5.9
// NavigationStackCompat — Sakshi Ingale

import PackageDescription

let package = Package(
    name: "NavigationStackCompat",
    platforms: [
        .iOS(.v14),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8)
    ],
    products: [
        .library(
            name: "NavigationStackCompat",
            targets: ["NavigationStackCompat"]
        )
    ],
    targets: [
        .target(
            name: "NavigationStackCompat",
            path: "Sources/NavigationStackCompat",
            exclude: [".DS_Store"],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        ),
        .testTarget(
            name: "NavigationStackCompatTests",
            dependencies: ["NavigationStackCompat"],
            path: "Tests/NavigationStackCompatTests",
            exclude: [".DS_Store"]
        )
    ],
    swiftLanguageVersions: [.v5]
)
