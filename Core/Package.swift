// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VitalsCore",
    targets: [
        .target(name: "VitalsCore"),
        .testTarget(name: "VitalsCoreTests", dependencies: ["VitalsCore"])
    ]
)
