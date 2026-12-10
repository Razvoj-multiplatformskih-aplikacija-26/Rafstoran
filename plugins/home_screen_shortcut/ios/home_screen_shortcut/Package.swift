// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "home_screen_shortcut",
  platforms: [.iOS("15.0")],
  products: [.library(name: "home-screen-shortcut", targets: ["home_screen_shortcut"])],
  dependencies: [.package(name: "FlutterFramework", path: "../FlutterFramework")],
  targets: [
    .target(
      name: "home_screen_shortcut",
      dependencies: [.product(name: "FlutterFramework", package: "FlutterFramework")]
    )
  ]
)
