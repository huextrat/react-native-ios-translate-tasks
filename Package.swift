// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.87). CocoaPods users are unaffected; see IOSTranslateTasks.podspec.
// React Native's autolinker resolves this package through
// <app>/ios/build/generated/autolinking/libs/IOSTranslateTasks, so the dependency
// paths below are relative to that symlink, not to this package's install directory.
//
// SwiftPM can't build Swift and Objective-C++ in one target, so there are two:
// - IOSTranslateTasksSwift: the SwiftUI / Translation code (ios/swift), with no
//   React dependency;
// - IOSTranslateTasks: the Fabric component (Objective-C++) and its codegen
//   output, which uses the Swift view through ios/IOSTranslateTasksSwiftPM.h.
let package = Package(
    name: "IOSTranslateTasks",
    platforms: [.iOS("15.1")],
    products: [
        .library(name: "IOSTranslateTasks", targets: ["IOSTranslateTasks"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
    ],
    targets: [
        .target(
            name: "IOSTranslateTasksSwift",
            path: "ios/swift",
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("SwiftUI"),
            ]
        ),
        .target(
            name: "IOSTranslateTasks",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                "IOSTranslateTasksSwift",
            ],
            path: "ios",
            exclude: [
                "swift",
                // Legacy architecture only; SwiftPM autolinking is New Architecture only.
                "IOSTranslateTasksViewManager.mm",
            ],
            publicHeadersPath: ".",
            cSettings: [
                // SwiftPM autolinking is New Architecture only; CocoaPods gets
                // this from install_modules_dependencies.
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
            ],
            cxxSettings: [
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
                // Match the configuration-dependent C++ ABI of prebuilt React Native.
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release)),
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("Foundation"),
            ]
        ),
    ],
    swiftLanguageModes: [.v5],
    cxxLanguageStandard: .cxx20
)
