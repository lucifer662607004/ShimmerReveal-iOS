// swift-tools-version: 6.0
//
// ShimmerReveal — a two-phase SwiftUI loading placeholder.
// The outline draws itself on, then the skeleton shimmers until your data
// is ready.
//

import PackageDescription

let package = Package(
    name: "ShimmerReveal",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .watchOS(.v10),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "ShimmerReveal", targets: ["ShimmerReveal"]),
    ],
    targets: [
        .target(name: "ShimmerReveal"),
        .testTarget(
            name: "ShimmerRevealTests",
            dependencies: ["ShimmerReveal"]
        ),
    ]
)
