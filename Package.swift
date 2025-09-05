// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "UUIDV7",
  products: [
    .library(
      name: "UUIDV7",
      targets: ["UUIDV7"]
    )
  ],
  targets: [
    .target(
      name: "UUIDV7"
    ),
    .testTarget(
      name: "UUIDV7Tests",
      dependencies: ["UUIDV7"]
    ),
  ]
)
