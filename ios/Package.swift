// swift-tools-version:5.9
// מאפשר להריץ את בדיקות המנוע לבד: swift test
import PackageDescription

let package = Package(
    name: "MatzpenEngine",
    targets: [
        .target(name: "MatzpenEngine", path: "LogicGameInc2/Engine"),
        .testTarget(name: "MatzpenEngineTests", dependencies: ["MatzpenEngine"], path: "EngineTests"),
    ]
)
