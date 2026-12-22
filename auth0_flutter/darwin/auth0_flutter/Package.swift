// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "auth0_flutter",
    platforms: [
        .iOS("15.0"),
        .macOS("12.0"),
    ],
    products: [
        .library(name: "auth0-flutter", targets: ["auth0_flutter"]),
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/auth0/Auth0.swift", exact: "3.3.0"),
        .package(url: "https://github.com/auth0/JWTDecode.swift", exact: "4.0.0"),
        .package(url: "https://github.com/auth0/SimpleKeychain", exact: "1.3.0"),
    ],
    targets: [
        .target(
            name: "auth0_flutter",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "Auth0", package: "Auth0.swift"),
                .product(name: "JWTDecode", package: "JWTDecode.swift"),
                .product(name: "SimpleKeychain", package: "SimpleKeychain"),
            ],
            path: "Sources/auth0_flutter",
            swiftSettings: [
                .define("PASSKEYS_PLATFORM"),
                // Auth0.swift 3.3.0 is only published to SPM, so the My Account
                // profile API is only compiled in SPM builds. CocoaPods builds
                // stay on Auth0.swift 3.2.0 (see auth0_flutter.podspec).
                .define("MY_ACCOUNT_PROFILE"),
            ]
        ),
    ]
)
