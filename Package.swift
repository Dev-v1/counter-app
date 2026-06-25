// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CounterApp",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "CounterApp", targets: ["CounterApp"])
    ],
    targets: [
        .target(name: "CounterApp"),
        .testTarget(name: "CounterAppTests", dependencies: ["CounterApp"])
    ]
)
