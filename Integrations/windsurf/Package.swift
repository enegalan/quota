// swift-tools-version: 6.0
import PackageDescription

/// The Windsurf provider, as its own package.
let package = Package(
    name: "QuotaPluginWindsurf",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "quota-provider-windsurf", targets: ["QuotaPluginWindsurf"]),
    ],
    dependencies: [
        .package(path: "../../"),
    ],
    targets: [
        .executableTarget(
            name: "QuotaPluginWindsurf",
            dependencies: [
                .product(name: "PluginKit", package: "Quota"),
                .product(name: "ProviderSupport", package: "Quota"),
            ]
        ),
        .testTarget(
            name: "WindsurfProviderTests",
            dependencies: [
                "QuotaPluginWindsurf",
                .product(name: "PluginKit", package: "Quota"),
            ],
            resources: [.copy("Fixtures")]
        ),
    ]
)
