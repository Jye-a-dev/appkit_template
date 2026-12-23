// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppKitTemplate",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(
            name: "AppKitTemplate",
            targets: ["AppKitTemplate"]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppKitTemplate",
            path: "Sources/AppKitTemplate",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "AppKitTemplateTests",
            dependencies: ["AppKitTemplate"],
            path: "Tests/AppKitTemplateTests",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        )
    ]
)
