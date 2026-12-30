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
            url: "https://software.mobile.pendo.io/artifactory/ios-sdk-release/3.15.4.15176/pendo-ios-sdk-xcframework.3.15.4.15176.zip",
            checksum: "b0a908441ab648e21d83766c95712a819605ef85c0c724077fb184f3317c3241"
        ),
    ]
)
