// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "Commands",

  defaultLocalization: "en",

  platforms: [.macOS(.v26), .iOS(.v26), .macCatalyst(.v26), .tvOS(.v26), .watchOS(.v26)],

  products: [
    .library(
      name: "Commands",
      targets: ["Commands"]
    ),
    .library(
      name: "CommandsUI",
      targets: ["CommandsUI"]
    ),
    .library(
      name: "CommandsIntents",
      targets: ["CommandsIntents"]
    ),
  ],

  dependencies: [
    .package(url: "https://github.com/elegantchaos/ChaosTesting.git", from: "2.0.0"),
    .package(url: "https://github.com/elegantchaos/Icons.git", from: "1.0.3"),
    .package(url: "https://github.com/elegantchaos/Logger", from: "3.0.0"),
  ],

  targets: [
    .target(
      name: "Commands",
      dependencies: [
        .product(name: "Logger", package: "Logger")
      ],
      exclude: [
        "README.md"
      ]
    ),

    .target(
      name: "CommandsUI",
      dependencies: [
        "Commands",
        .product(name: "Icons", package: "Icons"),
      ],
      exclude: [
        "README.md"
      ],
      resources: [
        .process("Resources")
      ],
    ),

    .target(
      name: "CommandsIntents",
      dependencies: [
        "Commands"
      ],
      exclude: [
        "README.md"
      ],
      resources: [
        .process("Resources")
      ]
    ),

    .testTarget(
      name: "CommandsIntentsTests",
      dependencies: [
        "Commands",
        "CommandsIntents",
      ]
    ),

    .testTarget(
      name: "CommandsTests",
      dependencies: [
        "Commands",
        .product(name: "ChaosTesting", package: "ChaosTesting"),
      ]
    ),

    .testTarget(
      name: "CommandsUITests",
      dependencies: [
        "Commands",
        "CommandsUI",
        .product(name: "Icons", package: "Icons"),
      ],
      resources: [
        .process("Resources")
      ]
    ),

  ]
)
