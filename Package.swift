// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "LyricIsland",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "LyricIsland",
            path: "Sources/LyricIsland"
        )
    ]
)
