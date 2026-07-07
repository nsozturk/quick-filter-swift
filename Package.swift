// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "QuickFilterKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        .library(name: "QuickFilterCore", targets: ["QuickFilterCore"]),
        .library(name: "QuickFilterUIKit", targets: ["QuickFilterUIKit"]),
        .library(name: "QuickFilterSwiftUI", targets: ["QuickFilterSwiftUI"]),
    ],
    targets: [
        .target(name: "QuickFilterCore"),
        .target(name: "QuickFilterUIKit", dependencies: ["QuickFilterCore"]),
        .target(name: "QuickFilterSwiftUI", dependencies: ["QuickFilterCore"]),
        .testTarget(name: "QuickFilterCoreTests", dependencies: ["QuickFilterCore"]),
    ]
)
