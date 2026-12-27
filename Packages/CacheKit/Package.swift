// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CacheKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v14),
        .watchOS(.v10),
        .tvOS(.v17),
        .visionOS(.v1)
    ], products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "CacheKit",
            targets: ["CacheKit"]
        ),
    ],
    dependencies: [
        .package(path: "/Users/nosherkhalid/Downloads/iOS Projects/ImageFetchApp/Packages/CoreKit")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "CacheKit",
            dependencies: ["CoreKit"]
        ),
        .testTarget(
            name: "CacheKitTests",
            dependencies: ["CacheKit"]
        ),
    ]
)
