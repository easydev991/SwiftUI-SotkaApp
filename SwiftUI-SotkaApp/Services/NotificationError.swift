import Foundation

enum NotificationError: Error, LocalizedError {
    case denied

    var errorDescription: String? {
        String(localized: .errorNotificationPermission)
    }
}
