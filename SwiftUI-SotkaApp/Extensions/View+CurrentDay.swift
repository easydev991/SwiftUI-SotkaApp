import SwiftUI

extension View {
    func currentDay(_ day: Int?) -> some View {
        environment(\.currentDay, day ?? 1)
    }
}
