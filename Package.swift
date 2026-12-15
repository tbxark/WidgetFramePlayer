// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WidgetFramePlayer",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "WidgetFramePlayer", targets: ["WidgetFramePlayer"])
    ],
    targets: [
        .target(
            name: "WidgetFramePlayer",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
