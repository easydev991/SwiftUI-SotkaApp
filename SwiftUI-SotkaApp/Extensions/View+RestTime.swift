import SwiftUI

extension View {
    func restTimeBetweenSets(_ time: Int) -> some View {
        environment(\.restTime, time)
    }
}
