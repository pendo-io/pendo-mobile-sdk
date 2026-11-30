// swift-tools-version:5.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Pendo",
    platforms: [
        .iOS(.v11)
    ],
    products: [
        .library(
            name: "Pendo",
            targets: ["Pendo"])
    ],
    dependencies: [
    ],
    targets: [
        .binaryTarget(
            name: "Pendo",
            url: "https://software.mobile.pendo.io/artifactory/ios-sdk-release/3.15.1.14041/pendo-ios-sdk-xcframework.3.15.1.14041.zip",
            checksum: "6be2b995f48f18c695d6e3408d55e94382a05a58bf39d31ac934ddef61581e3c"
        ),
    ]
)
