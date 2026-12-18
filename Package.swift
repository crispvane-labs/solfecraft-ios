// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SolfecraftCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "SolfecraftCore",
            targets: ["SolfecraftCore"]
        ),
    ],
    targets: [
        .target(
            name: "SolfecraftCore",
            path: "SolfecraftCore/Sources/SolfecraftCore"
        ),
        .testTarget(
            name: "SolfecraftCoreTests",
            dependencies: ["SolfecraftCore"],
            path: "SolfecraftCore/Tests/SolfecraftCoreTests"
        ),
    ]
)
