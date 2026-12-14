// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CapacitorCommunityVolumeButtons",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapacitorCommunityVolumeButtons",
            targets: ["VolumeButtonsPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0")
    ],
    targets: [
        .target(
            name: "VolumeButtonsPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor")
            ],
            path: "ios/Sources/VolumeButtonsPlugin"),
        .testTarget(
            name: "VolumeButtonsPluginTests",
            dependencies: ["VolumeButtonsPlugin"],
            path: "ios/Tests/VolumeButtonsPluginTests")
    ]
)
