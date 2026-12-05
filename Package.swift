// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "IndexStoreKit",
    platforms: [.macOS(.v14)],
    products: [
        // Products define the executables and libraries a package produces, and make them visible to other packages.
        .library(
            name: "IndexStoreKit",
            targets: ["IndexStoreKit"]
        ),
    ],
    dependencies: [
        // indexstore-db has no semantic version tags, so it is pinned by release tag.
        .package(url: "https://github.com/swiftlang/indexstore-db.git", revision: "swift-6.4.3-RELEASE"),
    ],
    targets: [
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages this package depends on.
        .target(
            name: "IndexStoreKit",
            dependencies: [
                .product(name: "IndexStoreDB", package: "indexstore-db"),
            ],
            resources: [
                .copy("Resources/PrivacyInfo.xcprivacy")
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "IndexStoreKitTests",
            dependencies: [
                "IndexStoreKit",
                .product(name: "IndexStoreDB", package: "indexstore-db"),
            ],
            resources: [
                .copy("Configurations"),
            ]
        ),
    ]
)

// Supplementary
package.dependencies.append(contentsOf: [
    .package(url: "https://github.com/SwiftPackageIndex/SPIManifest.git", from: "0.12.0"),
])
