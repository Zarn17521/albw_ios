// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ALBWiOSCore",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "ALBWiOSCore", targets: ["ALBWiOSCore"])
    ],
    targets: [
        .target(name: "ALBWiOSCore"),
        .testTarget(name: "ALBWiOSCoreTests", dependencies: ["ALBWiOSCore"])
    ]
)
