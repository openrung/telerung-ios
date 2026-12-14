// SPDX-License-Identifier: MPL-2.0

import MtProtoKit
import SwiftSignalKit

/// Only the main application installs a fallback. Resolve it at the transport
/// boundary so credentials never enter saved ProxySettings or sharing links.
public final class TransportProxy {
    public static let shared = TransportProxy()

    private let provider = Atomic<(() -> MTSocksProxySettings?)?>(value: nil)

    public func installDefault(_ provider: @escaping () -> MTSocksProxySettings?) {
        _ = self.provider.swap(provider)
    }

    func resolve(_ configured: MTSocksProxySettings?) -> MTSocksProxySettings? {
        if let configured {
            return configured
        }
        let fallback = self.provider.with { $0 }
        return fallback?()
    }
}
