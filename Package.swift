// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "stack",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Stack",
            targets: ["Stack"]
        ),
        .library(
            name: "Stack Standard Library Integration",
            targets: ["Stack Standard Library Integration"]
        ),
        .library(
            name: "Stack Apple Foundation Integration",
            targets: ["Stack Apple Foundation Integration"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main",
            traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]
        ),
    ],
    targets: [
        .target(
            name: "Stack",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(
                    name: "Buffer Linear Bounded Primitive",
                    package: "buffer-linear"
                ),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(
                    name: "Memory Allocator Protocol",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Memory Small", package: "memory-allocation"),
            ]
        ),
        .target(
            name: "Stack Standard Library Integration",
            dependencies: [.target(name: "Stack")]
        ),
        .target(
            name: "Stack Apple Foundation Integration",
            dependencies: [
                .target(name: "Stack"),
                .target(name: "Stack Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "Stack Tests",
            dependencies: [
                .target(name: "Stack"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Tagged", package: "tagged"),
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
