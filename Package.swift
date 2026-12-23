// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HangulToggle",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "HangulToggle", path: "Sources/HangulToggle")
    ]
)
