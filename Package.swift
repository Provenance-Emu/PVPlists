// swift-tools-version: 6.0
import Foundation
import PackageDescription

// The release workflow stamps this declaration on the tagged commit.
let binaryRelease: (version: String, checksums: [String: String])? = ("1.0.0", ["PVPlists": "ead5465a419642fccf83633564e53c31eb3fb6504bfa6f6003d6ea0ba07e2afc"])
let environment = ProcessInfo.processInfo.environment
let buildFromSource = binaryRelease == nil || environment["PV_BUILD_FROM_SOURCE"] != nil
let buildingRelease = environment["PV_XCFRAMEWORK_BUILD"] != nil

let binaryTargets: [Target] = binaryRelease.map { release in
    release.checksums.sorted { $0.key < $1.key }.map { module, checksum in
        .binaryTarget(
            name: module,
            url: "https://github.com/Provenance-Emu/PVPlists/releases/download/\(release.version)/\(module).xcframework.zip",
            checksum: checksum
        )
    }
} ?? []

let package = Package(
    name: "PVPlists",
    platforms: [
        .iOS(.v17),
        .watchOS(.v9),
        .macCatalyst(.v17),
        .tvOS(.v17),
        .macOS(.v14),
        .visionOS(.v1)
    ],
    products: [
        .library(name: "PVPlists", type: buildingRelease && buildFromSource ? .dynamic : nil, targets: buildFromSource ? ["PVPlists"] : ["PVPlists", "PVPlistsBinarySupport"])
    ],
    dependencies: [
        .package(url: "https://github.com/Provenance-Emu/PVLogging.git", .upToNextMinor(from: "1.0.1"))
    ],
    targets: buildFromSource ? [
        .target(
            name: "PVPlists",
            dependencies: [
                .product(name: "PVLoggingCore", package: "PVLogging")
            ],
            path: "Sources/PVPlists"
        ),
    ] + (buildingRelease ? [] : [
        .testTarget(
            name: "PVPlistsTests",
            dependencies: ["PVPlists"],
            path: "Tests/PVPlistsTests"
        )
    ]) : binaryTargets + [
        .target(name: "PVPlistsBinarySupport", dependencies: [.product(name: "PVLoggingCore", package: "PVLogging")], path: "Support")
    ],
    swiftLanguageModes: [.v5, .v6]
)
