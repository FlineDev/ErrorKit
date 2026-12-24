// swift-tools-version: 6.4
import PackageDescription

let package = Package(
   name: "ErrorKit",
   defaultLocalization: "en",
   platforms: [.macOS(.v12), .iOS(.v15), .tvOS(.v15), .watchOS(.v9), .macCatalyst(.v15)],
   products: [.library(name: "ErrorKit", targets: ["ErrorKit"])],
   dependencies: [
      // CryptoKit is not available on Linux, so we need Swift Crypto.
      // The wide range is safe because only `SHA256.hash(data:)` is used, which is the same in all of these versions.
      .package(url: "https://github.com/apple/swift-crypto.git", "3.11.0"..<"6.0.0")
   ],
   targets: [
      .target(
         name: "ErrorKit",
         dependencies: [
            .product(
               name: "Crypto",
               package: "swift-crypto",
               condition: .when(platforms: [.android, .linux, .openbsd, .wasi, .windows])
            )
         ],
         resources: [
            .process("Resources/Localizable.xcstrings"),
            .process("Resources/PrivacyInfo.xcprivacy"),
         ]
      ),
      .testTarget(name: "ErrorKitTests", dependencies: ["ErrorKit"]),
   ]
)
