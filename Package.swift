// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
//
// SwiftPM cannot compile Swift and Objective-C++ in one target, so the module
// is split in two with a one-way dependency (Swift -> bridge):
//
//   GuidesAndSurveysBridge  Objective-C++ RN module (RNGuidesAndSurveys.mm). It
//                           reaches the Swift implementation through the
//                           RNGuidesAndSurveysImplementing protocol and the
//                           RNGuidesAndSurveysSharedImpl() factory, both declared
//                           in ios/Interface/RNGuidesAndSurveysBridging.h.
//   GuidesAndSurveys        Swift implementation. Imports the bridge, conforms to
//                           the protocol, and exports the factory via @_cdecl.
//
// The React Native packages are resolved by the autolinker relative to
// build/generated/autolinking/libs/GuidesAndSurveys in the app.
let package = Package(
    name: "GuidesAndSurveys",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "GuidesAndSurveys", targets: ["GuidesAndSurveys"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
    ],
    targets: [
        // Native Fullstory Guides & Surveys SDK. Keep the version in sync with
        // GuidesAndSurveys.podspec.
        .binaryTarget(
            name: "FullstoryGuidesAndSurveys",
            url: "https://ios-releases.fullstory.com/guides-and-surveys/FullstoryGuidesAndSurveys-0.1.7-xcframework.zip",
            checksum: "4307d002ca1a770697338992d86b11a58c7a0ebf84c81aa2ebca2c4ab4400e5b"
        ),
        .target(
            name: "GuidesAndSurveysBridge",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
            ],
            path: "ios",
            sources: ["RNGuidesAndSurveys.mm"],
            publicHeadersPath: "Interface",
            cSettings: [
                .headerSearchPath("."),
            ],
            cxxSettings: [
                .headerSearchPath("."),
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release)),
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("Foundation"),
            ]
        ),
        .target(
            name: "GuidesAndSurveys",
            dependencies: [
                "GuidesAndSurveysBridge",
                "FullstoryGuidesAndSurveys",
            ],
            path: "ios",
            sources: [
                "RNGuidesAndSurveysImpl.swift",
                "SurveyHostInstaller.swift",
            ],
            swiftSettings: [
                // The sources predate Swift 6 strict concurrency.
                .swiftLanguageMode(.v5),
            ]
        ),
    ],
    cxxLanguageStandard: .cxx20
)
