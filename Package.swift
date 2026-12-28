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
        .library(name: "Stack Atomic", targets: ["Stack Atomic"]),
        .library(name: "Stack Test Support", targets: ["Stack Test Support"]),
    ],
    traits: [
        .trait(name: "Atomic", description: "Stack Atomic: a lock-free stack with a take-all, over CPU")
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
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear"]),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Memory"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]),
    ],
    targets: [
        .target(
            name: "Stack",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Memory Small", package: "memory"),
            ]
        ),
        .testTarget(
            name: "Stack Tests",
            dependencies: [
                .target(name: "Stack"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Random", package: "random"),
            ]
        ),
        .target(
            name: "Stack Atomic",
            dependencies: [
                .target(name: "Stack"),
                .product(name: "CPU", package: "cpu", condition: .when(traits: ["Atomic"])),
            ]
        ),
        .target(
            name: "Stack Test Support",
            dependencies: [
                .target(name: "Stack Atomic")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Stack Atomic Tests",
            dependencies: [
                .target(name: "Stack"),
                .target(name: "Stack Atomic"),
                .target(name: "Stack Test Support"),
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
