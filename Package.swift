// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "DoubleCryptoCore",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "DoubleCryptoCore", targets: ["DoubleCryptoCore"]),
        .executable(name: "DoubleCryptoApp", targets: ["DoubleCryptoApp"])
    ],
    targets: [
        .target(
            name: "DoubleCryptoCore",
            resources: [.process("Resources")]
        ),
        .executableTarget(
            name: "DoubleCryptoApp",
            dependencies: ["DoubleCryptoCore"]
        ),
        .testTarget(
            name: "DoubleCryptoCoreTests",
            dependencies: ["DoubleCryptoCore"]
        )
    ]
)
