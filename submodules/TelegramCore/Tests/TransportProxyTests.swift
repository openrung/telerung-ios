// SPDX-License-Identifier: MPL-2.0

import XCTest
import MtProtoKit
@testable import TelegramCore

final class TransportProxyTests: XCTestCase {
    func testUserSelectionTakesPrecedenceAndClearingItRestoresDefault() {
        let proxy = TransportProxy()
        let local = MTSocksProxySettings(ip: "127.0.0.1", port: 4321, username: "test-user", password: "test-password", secret: nil)
        let selected = MTSocksProxySettings(ip: "192.0.2.1", port: 1080, username: nil, password: nil, secret: nil)
        var calls = 0
        proxy.installDefault {
            calls += 1
            return local
        }
        XCTAssertTrue(proxy.resolve(selected) === selected)
        XCTAssertEqual(calls, 0)
        XCTAssertTrue(proxy.resolve(nil) === local)
        XCTAssertTrue(proxy.resolve(selected) === selected)
        XCTAssertTrue(proxy.resolve(nil) === local)
        XCTAssertFalse(local.description.contains("test-user"))
        XCTAssertFalse(local.description.contains("test-password"))
    }

    func testNoProviderOrFailedStartLeavesTransportDirect() {
        let proxy = TransportProxy()
        XCTAssertNil(proxy.resolve(nil))
        proxy.installDefault { nil }
        XCTAssertNil(proxy.resolve(nil))
    }
}
