// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-7617",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 7617", targets: ["IETF RFC 7617"]),
        .library(
            name: "IETF RFC 7617 Standard Library Integration",
            targets: ["IETF RFC 7617 Standard Library Integration"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/incits-4-1986", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: ["Append", "IteratorLeaves", "Map", "Product", "Skip", "Either", "Iterator", "Collection"]
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser", "Serializer"]),
    ],
    targets: [
        .target(
            name: "IETF RFC 7617",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "INCITS 4 1986", package: "incits-4-1986"),
                .product(name: "Binary", package: "binary"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "Parser", package: "parser"),
                .product(name: "ASCII", package: "ascii"),
            ]
        ),
        .target(
            name: "IETF RFC 7617 Standard Library Integration",
            dependencies: [
                .target(name: "IETF RFC 7617")
            ]
        ),
        .testTarget(
            name: "IETF RFC 7617 Standard Library Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 7617"),
                .target(name: "IETF RFC 7617 Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 7617 Tests",
            dependencies: [
                .target(name: "IETF RFC 7617"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
