import SwiftUI

extension View {
    func reviewRequestHandling(requestDelay: TimeInterval = 0.8) -> some View {
        modifier(ReviewRequestModifier(requestDelay: requestDelay))
    }
}
