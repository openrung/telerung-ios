# TeleRung for iOS

TeleRung is an **unofficial Telegram client** that embeds the
[OpenRung SDK](https://github.com/openrung/openrung-sdk). It is based on
[Telegram iOS 13.5](https://github.com/TelegramMessenger/Telegram-iOS/commit/4334a025cfdfcbf10ed5d98d5f07914797e7c19f)
and follows [TeleRung for Android](https://github.com/openrung/telerung-android).
Telegram does not make or endorse TeleRung.

The main app tries Telegram data centers directly first. If the direct path
fails, OpenRung can carry those TCP connections through a relay. Selecting a
proxy in Telegram overrides OpenRung. No VPN or device-wide proxy is required.

Use a test account. Relays can see the destination and connection timing.
Telegram's MTProto encryption remains in place. OpenRung telemetry is disabled.
Read [what the SDK sends](https://github.com/openrung/openrung-sdk#what-the-sdk-sends)
before testing. Calls, push notifications, app extensions, web content and other
connections outside the main app's account transport are outside this integration.

## Build for Simulator

Use Apple silicon, macOS, Xcode with an iOS Simulator runtime and the Metal
toolchain, Python 3 and Go 1.26. If `xcrun metal --version` reports a missing
component, run `xcodebuild -downloadComponent MetalToolchain`. See [versions.json](versions.json) for the upstream toolchain pins.
TeleRung requires iOS 17 or later. The sample configuration registers the
`telerung://` scheme so it can coexist with Telegram.

```sh
git clone https://github.com/openrung/openrung-sdk.git
git clone https://github.com/openrung/telerung-ios.git
cd telerung-ios
git submodule update --init --depth 1 --jobs 6
./openrung/build-sdk.sh
cp openrung/configuration.example.json openrung/configuration.json
```

Set your own `api_id` and `api_hash` from [my.telegram.org](https://my.telegram.org/apps)
in the ignored `openrung/configuration.json` before signing in. The example contains
placeholders. Use a unique bundle ID and your Apple team ID for a device build.

```sh
python3 build-system/Make/Make.py --overrideXcodeVersion \
  --cacheDir="$HOME/telegram-bazel-cache" build \
  --configurationPath=openrung/configuration.json --xcodeManagedCodesigning \
  --configuration=debug_sim_arm64 --buildNumber=1
```

The simulator build uses no provisioning profiles. Extract
`bazel-bin/Telegram/Telegram.ipa` and install `Payload/Telegram.app` on a simulator.
For device signing and project generation, see the
[upstream build guide](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/README.md).
Use this checkout, the patched SDK and your own configuration throughout.

## Integration and tests

- [Application.swift](Telegram/Telegram-iOS/Application.swift) registers a lazy,
  process-local SOCKS5 endpoint. The app starts the SDK once, on demand.
  An unavailable SDK leaves Telegram's direct transport in place.
- [TelegramCore](submodules/TelegramCore/Sources/Network/Network.swift) chooses
  the transport proxy at account startup and on proxy changes. Both the Rust
  engine and MtProtoKit receive the same settings. The helper adds no retries.
- [The SDK build](openrung/build-sdk.sh) uses a temporary copy of OpenRung
  0.3.3. Set `OPENRUNG_SDK` if its Git checkout is elsewhere.
  The stock SDK accepts hostnames. TeleRung adds the same
  [address list](openrung/telegram.go) and [host matcher](openrung/hosts.patch)
  as [Android](https://github.com/openrung/telerung-android/tree/820706e970a030a9eb022f5e88739dd3b6e834c5/openrung)
  so `telegram-dc.invalid` selects Telegram's published IPv4 and IPv6 ranges.

```sh
export DESTINATION='platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'
./openrung/build-sdk.sh test
./openrung/test-integration.sh
```

Choose an installed simulator for `DESTINATION`. The first script checks Go
formatting, vet, race tests, module licenses and the Swift SDK suite. The second
compiles the app adapter and tests proxy selection, credential redaction and
SOCKS address encoding in isolation. Neither requires a Telegram account.
To run the full MtProtoKit suite on macOS, use
`(cd submodules/MtProtoKit && swift test --build-system native)`.

The OpenRung SDK and the added files marked MPL-2.0 use the
[Mozilla Public License 2.0](openrung/LICENSE). The app bundles the SDK's
[third-party notices](https://github.com/openrung/openrung-sdk/blob/a0ce31991333f5e84f91ae4906f06506cb5a0dd5/THIRD_PARTY_NOTICES.md).
Upstream code retains its original licensing and attribution.
