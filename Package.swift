// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "BatteryMonitor",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "BatteryMonitor", targets: ["BatteryMonitor"])
    ],
    targets: [
        .executableTarget(
            name: "BatteryMonitor",
            dependencies: [],
            linkerSettings: [
                .linkedFramework("IOKit"),
                .linkedFramework("Foundation"),
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI")
            ]
        )
    ]
)
