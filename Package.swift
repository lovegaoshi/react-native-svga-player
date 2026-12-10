// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.89). CocoaPods users are unaffected; see the podspec.
// The two React Native packages are resolved by the autolinker relative to
// build/generated/autolinking/libs/RNSvgaPlayer in the app.
//
// The ObjC++ Fabric view (RNSvgaPlayer) and the Swift SVGAPlayer wrapper
// (RNSvgaPlayerImpl) are bidirectionally coupled through ObjC interop, and
// SwiftPM cannot compile Swift and ObjC/C++ in a single target, so they are
// split: the Swift target depends on SVGAPlayer, the ObjC++ target depends
// on the Swift target (and imports its generated header).
//
// SVGAPlayer itself ships no Package.swift upstream, so the 2.5.7 sources
// (the version the podspec resolves) are vendored under ios/Vendor; see
// ios/Vendor/README.md. The Objective-C Protobuf runtime it needs comes from
// the castlabs/protobuf-spm binary package (3.13.0 — the only published SPM
// wrapper for the GPB runtime; its macros remain compatible with SVGAPlayer's
// generated pbobjc code), and SSZipArchive from the official ZipArchive
// Swift package.

let package = Package(
    name: "RNSvgaPlayer",
    platforms: [.iOS("15.1")],
    products: [
        .library(name: "RNSvgaPlayer", targets: ["RNSvgaPlayer"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/ziparchive/ZipArchive", from: "2.4.2"),
        .package(url: "https://github.com/castlabs/protobuf-spm", exact: "3.13.0"),
    ],
    targets: [
        .target(
            name: "SVGAPlayer",
            dependencies: [
                .product(name: "Protobuf", package: "protobuf-spm"),
                .product(name: "ZipArchive", package: "ZipArchive"),
            ],
            path: "ios/Vendor/SVGAPlayer",
            exclude: ["LICENSE"],
            publicHeadersPath: ".",
            cSettings: [
                .headerSearchPath("pbobjc"),
                .define("GPB_USE_PROTOBUF_FRAMEWORK_IMPORTS", to: "1"),
            ],
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("UIKit"),
                .linkedLibrary("z"),
            ]
        ),
        .target(
            name: "RNSvgaPlayerImpl",
            dependencies: [
                .target(name: "SVGAPlayer"),
            ],
            path: "ios/impl"
        ),
        .target(
            name: "RNSvgaPlayer",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .target(name: "RNSvgaPlayerImpl"),
                .target(name: "SVGAPlayer"),
            ],
            path: "ios",
            exclude: [
                "RNSvgaPlayer.xcodeproj",
                "RNSvgaPlayer.xcworkspace",
                "Vendor",
                "impl",
            ],
            sources: ["RNSvgaPlayer.h", "RNSvgaPlayer.mm"],
            publicHeadersPath: ".",
            cxxSettings: [
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release)),
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("Foundation"),
                .linkedFramework("CoreGraphics"),
            ]
        ),
    ],
    cxxLanguageStandard: .cxx20
)
