# SPDX-License-Identifier: MPL-2.0
load("@build_bazel_rules_apple//apple:apple.bzl", "apple_static_xcframework_import")
load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

apple_static_xcframework_import(
    name = "OpenRungCore",
    xcframework_imports = glob(["sdk/OpenRungCore.xcframework/**"]),
    sdk_dylibs = ["libresolv"],
)

swift_library(
    name = "OpenRung",
    module_name = "OpenRung",
    srcs = glob(["sdk/Sources/OpenRung/**/*.swift"]),
    deps = [":OpenRungCore"],
    visibility = ["//Telegram:__pkg__"],
)

exports_files(["sdk/THIRD_PARTY_NOTICES.md", "LICENSE"])
