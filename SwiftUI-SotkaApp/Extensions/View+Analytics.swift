import SwiftUI

extension View {
    func trackScreen(_ screen: AnalyticsEvent.AppScreen) -> some View {
        modifier(ScreenAnalyticsModifier(screen: screen))
    }
}
