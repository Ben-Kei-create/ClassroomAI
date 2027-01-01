// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClassroomCore",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [.library(name: "ClassroomCore", targets: ["ClassroomCore"])],
    targets: [
        .target(name: "ClassroomCore", path: "Core", resources: [.process("Resources")]),
        .testTarget(name: "ClassroomCoreTests", dependencies: ["ClassroomCore"], path: "Tests/CoreTests")
    ]
)
