// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NimbusKit",
    defaultLocalization: "ru",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "NimbusKit", targets: ["NimbusKit"])
    ],
    targets: [
        .target(name: "NimbusKit"),
        .testTarget(name: "NimbusKitTests", dependencies: ["NimbusKit"])
    ]
)
