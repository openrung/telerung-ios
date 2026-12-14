#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
# Compile the SDK bridge and test both sides of the transport boundary without
# building the full client or starting a Telegram session.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mt=submodules/MtProtoKit
mkdir -p "$work/MtProtoKit/include/MtProtoKit" "$work/SwiftSignalKit" "$work/TelegramCore" \
    "$work/Lib" "$work/SocketTests" "$work/Tests"
cp "$mt/PublicHeaders/MtProtoKit/MTApiEnvironment.h" "$work/MtProtoKit/include/MtProtoKit/"
cp "$mt/Sources/MTApiEnvironment.m" "$work/MtProtoKit/"
cp "$mt/Tests/MTSocksConnectRequestTests.m" "$mt/Sources/MTSocksConnectRequest.h" "$work/SocketTests/"
cp submodules/SSignalKit/SwiftSignalKit/Source/Atomic.swift "$work/SwiftSignalKit/"
cp submodules/TelegramCore/Sources/Network/TransportProxy.swift "$work/TelegramCore/"
cp submodules/TelegramCore/Tests/TransportProxyTests.swift "$work/Tests/"
cp Telegram/Telegram-iOS/Application.swift "$work/Lib/"
cp -R openrung/sdk "$work/"
cd "$work"
cat > Package.swift <<'SWIFT'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TransportTests",
    platforms: [.iOS(.v17)],
    products: [.library(name: "TransportTests", targets: ["Lib"])],
    targets: [
        .binaryTarget(name: "OpenRungCore", path: "sdk/OpenRungCore.xcframework"),
        .target(name: "OpenRung", dependencies: ["OpenRungCore"], path: "sdk/Sources/OpenRung",
                exclude: ["OpenRungURLSession.swift"],
                linkerSettings: [.linkedLibrary("resolv")]),
        .target(name: "MtProtoKit", path: "MtProtoKit"),
        .target(name: "SwiftSignalKit", path: "SwiftSignalKit"),
        .target(name: "TelegramCore", dependencies: ["MtProtoKit", "SwiftSignalKit"], path: "TelegramCore"),
        .target(name: "Lib", dependencies: ["TelegramCore", "MtProtoKit", "OpenRung"], path: "Lib"),
        .testTarget(name: "SocketTests", path: "SocketTests"),
        .testTarget(name: "ProxyTests", dependencies: ["Lib", "TelegramCore", "MtProtoKit"], path: "Tests")
    ]
)
SWIFT
xcodebuild test -scheme TransportTests -parallel-testing-enabled NO -collect-test-diagnostics never \
    -destination "${DESTINATION:-platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5}"
