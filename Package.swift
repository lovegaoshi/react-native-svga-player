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
// on the Swift target (via its generated header under CocoaPods, or the
// manual declarations in RNSvgaPlayerImplDecls.h under SwiftPM, where the
// generated header is only reachable through a module map).
//
// SwiftPM also rejects a target whose umbrella header (<Target>.h) sits in a
// directory containing subdirectories, so the ObjC++ sources live in their
// own flat ios/RNSvgaPlayer/ directory, and the vendored SVGAPlayer sources
// are flat (the generated pbobjc code has its own target/directory instead
// of a pbobjc/ subdir next to the SVGAPlayer.h umbrella).
//
// SVGAPlayer itself ships no Package.swift upstream, so the 2.5.7 sources
// (the version the podspec resolves) are vendored under ios/Vendor; see
// ios/Vendor/README.md. The Objective-C Protobuf runtime it needs comes from
// the castlabs/protobuf-spm binary package (3.13.0 — the only published SPM
// wrapper for the GPB runtime; its macros remain compatible with SVGAPlayer's
// generated pbobjc code), and SSZipArchive from the official ZipArchive
// Swift package, pinned to 2.4.3: ZipArchive 2.5.0 raised its iOS floor to
// 15.5, above this package's (and React Native 0.89 apps') 15.1.

let package = Package(
    name: "RNSvgaPlayer",
    platforms: [.iOS("15.1")],
    products: [
        .library(name: "RNSvgaPlayer", targets: ["RNSvgaPlayer"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/ziparchive/ZipArchive", exact: "2.4.3"),
        .package(url: "https://github.com/castlabs/protobuf-spm", exact: "3.13.0"),
    ],
    targets: [
        // Mirrors the SVGAPlayer podspec's subspecs: Core (ARC) depends on
        // ProtoFiles, whose protoc-generated code is manual-retain/release
        // (requires_arc = false upstream) and must not compile under ARC.
        .target(
            name: "SVGAPlayerProtoFiles",
            dependencies: [
                .product(name: "Protobuf", package: "protobuf-spm"),
            ],
            path: "ios/Vendor/SVGAPlayerProtoFiles",
            publicHeadersPath: ".",
            cSettings: [
                // The castlabs binary omits the *_PackagePrivate.h headers
                // that GPBProtocolBuffers_RuntimeSupport.h imports; the
                // vendored v3.13.0 copies live in ios/Vendor/ProtobufPrivate.
                .headerSearchPath("../ProtobufPrivate"),
                .define("GPB_USE_PROTOBUF_FRAMEWORK_IMPORTS", to: "1"),
                .unsafeFlags(["-fno-objc-arc"]),
            ]
        ),
        .target(
            name: "SVGAPlayer",
            dependencies: [
                .target(name: "SVGAPlayerProtoFiles"),
                .product(name: "Protobuf", package: "protobuf-spm"),
                .product(name: "ZipArchive", package: "ZipArchive"),
            ],
            path: "ios/Vendor/SVGAPlayer",
            exclude: ["LICENSE"],
            publicHeadersPath: ".",
            cSettings: [
                // Core sources include Svga.pbobjc.h, whose imports are
                // framework-style only with this define (see ProtoFiles).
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
            path: "ios/RNSvgaPlayer",
            sources: ["RNSvgaPlayer.h", "RNSvgaPlayer.mm", "RNSvgaPlayerImplDecls.h"],
            publicHeadersPath: ".",
            cxxSettings: [
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release)),
                // install_modules_dependencies(s) adds this under CocoaPods.
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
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
