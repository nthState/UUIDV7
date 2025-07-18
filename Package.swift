// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "UUIDV7",
  platforms: [.visionOS(.v1), .iOS(.v12), .macOS(.v12)],
  products: [
    .library(name: "UUIDV7", targets: ["UUIDV7"])
  ],
  dependencies: [
    .package(url: "https://github.com/realm/SwiftLint.git", from: "0.59.1")
  ],
  targets: [
    .target(
      name: "UUIDV7",
      plugins: [
        .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLint")
      ]
    ),
    .testTarget(
      name: "UUIDV7Tests",
      dependencies: ["UUIDV7"],
      plugins: [
        .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLint")
      ]
    )
  ]
)
