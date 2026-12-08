// swiftlint:disable:next banned_import - UIApplication.open — открытие внешних ссылок, недоступно в SwiftUI
import UIKit.UIApplication

public enum URLOpener {
    @MainActor
    public static func open(_ url: URL?) {
        if let url, UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
}
