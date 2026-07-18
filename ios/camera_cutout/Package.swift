// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "camera_cutout",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "camera-cutout", targets: ["camera_cutout"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "camera_cutout",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
