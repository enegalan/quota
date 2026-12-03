// swift-tools-version: 6.0
import PackageDescription

/// The Gemini CLI provider, as its own package.
let package = Package(
    name: "QuotaPluginGemini",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "quota-provider-gemini", targets: ["QuotaPluginGemini"]),
    ],
    dependencies: [
        .package(path: "../../"),
    ],
    targets: [
        .executableTarget(
            name: "QuotaPluginGemini",
            dependencies: [
                .product(name: "PluginKit", package: "Quota"),
                .product(name: "ProviderSupport", package: "Quota"),
            ]
        ),
        .testTarget(
            name: "GeminiProviderTests",
            dependencies: [
                "QuotaPluginGemini",
                .product(name: "PluginKit", package: "Quota"),
            ],
            resources: [.copy("Fixtures")]
        ),
    ]
)
