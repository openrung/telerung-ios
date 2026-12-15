<div align="center">

<img src=".github/telerung.svg" width="128" alt="TeleRung app icon">

# TeleRung for iOS

**An unofficial Telegram client, minimally modified to add the [OpenRung SDK](https://github.com/openrung/openrung-sdk).**

[![Build for Simulator](https://img.shields.io/badge/Build-for%20Simulator-10433B?logo=apple&logoColor=white)](openrung/README.md#build-for-simulator)
[![OpenRung SDK 0.3.3](https://img.shields.io/badge/OpenRung%20SDK-0.3.3-1D8A4F)](https://github.com/openrung/openrung-sdk)
[![iOS 17+](https://img.shields.io/badge/iOS-17%2B-lightgrey)](openrung/README.md#build-for-simulator)

[TeleRung for Android](https://github.com/openrung/telerung-android) · [WikiRung for Android](https://github.com/openrung/wikirung-android) · [WikiRung for iOS](https://github.com/openrung/wikirung-ios)

</div>

---

TeleRung is [Telegram for iOS](https://github.com/TelegramMessenger/Telegram-iOS)
with one addition: the OpenRung SDK. It shows what the SDK does in a real app:
Telegram connects directly while it can, and when the direct connection to
Telegram's data centers fails, the SDK carries those connections through an
OpenRung relay. No VPN, no device-wide proxy, nothing else on the device changes.

```mermaid
flowchart LR
    app["TeleRung"] -- "direct" --> dc["Telegram"]
    app -. "if direct fails" .-> relay["OpenRung relay"] -.-> dc
```

## The integration

The SDK starts once, on demand, and its loopback proxy becomes Telegram's
default transport proxy:

```swift
let config = OpenRungConfig(hosts: ["telegram-dc.invalid"], mode: .auto, telemetry: false)
guard (try? OpenRung.start(config)) == true, let endpoint = OpenRung.proxy else { return nil }
// endpoint becomes Telegram's default SOCKS5 proxy
```

| File | Change |
| --- | --- |
| [`Application.swift`](Telegram/Telegram-iOS/Application.swift) | Starts the SDK and registers its proxy. If the SDK is unavailable, Telegram connects directly. |
| [`Network.swift`](submodules/TelegramCore/Sources/Network/Network.swift) | Gives that proxy to Telegram's transport. A proxy the user selects in Telegram still wins. |
| [`openrung/telegram.go`](openrung/telegram.go), [`openrung/hosts.patch`](openrung/hosts.patch) | Telegram reaches its data centers by IP address, so the build adds one declaration, `telegram-dc.invalid`, that matches Telegram's published ranges. |

Everything else is what an unofficial client needs: its own name, icon and
bundle ID. [Integration notes, build and tests](openrung/README.md).

## Get it

There is no published iOS build yet. [Build it for Simulator](openrung/README.md#build-for-simulator)
on an Apple silicon Mac, or [download the Android APK](https://github.com/openrung/telerung-android/releases/latest).

> [!NOTE]
> TeleRung is not made or endorsed by Telegram. Use a test account. A relay
> sees which Telegram data center a connection goes to, and when; Telegram's
> MTProto encryption stays in place. Read
> [what the SDK sends](https://github.com/openrung/openrung-sdk#what-the-sdk-sends)
> before you use it. Calls, push notifications, app extensions and web content
> are outside this integration.

## License

The OpenRung SDK and the added files marked MPL-2.0 use the
[Mozilla Public License 2.0](openrung/LICENSE). Upstream Telegram code keeps
its original licensing and attribution.
