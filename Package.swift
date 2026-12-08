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
            url: "https://software.mobile.pendo.io/artifactory/ios-sdk-release/3.15.2.14217/pendo-ios-sdk-xcframework.3.15.2.14217.zip",
            checksum: "e4531db8794fd5b3e4f26100199c9a4e83e58e93e10dd776480f39b56f64fa3d"
        ),
    ]
)
