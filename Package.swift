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
            url: "https://software.mobile.pendo.io/artifactory/ios-sdk-release/3.15.3.14833/pendo-ios-sdk-xcframework.3.15.3.14833.zip",
            checksum: "cec99dc473954202678e377f031a235af592e7ef1aeb00a9ac234f2f8918fa91"
        ),
    ]
)
