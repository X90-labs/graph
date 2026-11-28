// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GraphDesktopMacOS",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "GraphDesktopMacOS",
            path: "Sources/GraphDesktopMacOS"
        )
    ]
)
