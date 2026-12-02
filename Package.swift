// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SpotlightKit",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "SpotlightKit",
            targets: ["SpotlightKit"]
        )
    ],
    targets: [
        .target(
            name: "SpotlightKit",
            path: "Sources/SpotlightKit"
        ),
        .testTarget(
            name: "SpotlightKitTests",
            dependencies: ["SpotlightKit"],
            path: "Example/Tests/SpotlightUnitTests"
        )
    ]
)
