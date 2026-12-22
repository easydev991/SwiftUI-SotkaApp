import SwiftUI

struct ScreenAnalyticsModifier: ViewModifier {
    @Environment(\.analyticsService) private var analytics
    let screen: AnalyticsEvent.AppScreen

    func body(content: Content) -> some View {
        content.onAppear {
            analytics.log(.screenView(screen: screen))
        }
    }
}
