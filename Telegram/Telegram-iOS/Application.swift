import UIKit
import TelegramCore
import MtProtoKit
import OpenRung

// Lazy static initialization runs once, on the first account network that needs it.
private enum TeleRung {
    static let proxy: MTSocksProxySettings? = {
        let config = OpenRungConfig(hosts: ["telegram-dc.invalid"], mode: .auto, telemetry: false)
        guard (try? OpenRung.start(config)) == true, let endpoint = OpenRung.proxy,
              let port = UInt16(exactly: endpoint.port), port != 0 else {
            return nil
        }
        return MTSocksProxySettings(ip: endpoint.host, port: port, username: endpoint.username,
                                    password: endpoint.password, secret: nil)
    }()
}

@objc(Application) class Application: UIApplication {
    override init() {
        super.init()
        TransportProxy.shared.installDefault { TeleRung.proxy }
    }

    override func sendEvent(_ event: UIEvent) {
        super.sendEvent(event)
    }
}
