// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClaudeAccounts",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "ClaudeAccountsCore"),
        .executableTarget(name: "ClaudeAccounts", dependencies: ["ClaudeAccountsCore"]),
        .testTarget(name: "ClaudeAccountsCoreTests", dependencies: ["ClaudeAccountsCore"]),
    ],
    swiftLanguageModes: [.v5]
)
