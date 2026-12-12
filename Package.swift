// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Shitng",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "GridMapLegacy",
            targets: ["GridMapLegacy"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/magicien/GLTFSceneKit",
            branch: "master"
        )
    ],
    targets: [
        .target(
            name: "GridMapLegacy",
            dependencies: [
                .product(name: "GLTFSceneKit", package: "GLTFSceneKit")
            ],
            path: "GridMapLegacy",
            exclude: ["ShitngApp.swift"]
        )
    ]
)
