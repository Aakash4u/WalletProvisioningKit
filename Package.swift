// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
	name: "WalletProvisioningKit",
	platforms: [
		.iOS(.v16),
		.macOS(.v13)
	],
	products: [
		.library(
			name: "WalletProvisioningKit",
			targets: ["WalletProvisioningKit"]
		),
	],
	targets: [
		.target(
			name: "WalletProvisioningKit"
		),
		.testTarget(
			name: "WalletProvisioningKitTests",
			dependencies: ["WalletProvisioningKit"]
		),
	]
)
