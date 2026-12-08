import SwiftUI

struct DayActivitySelectionView: View {
    @Environment(\.dismiss) private var dismiss

    private var activities: [DayActivityType] {
        DayActivityType.allCases.filter { $0 != selectedActivity }
    }

    let onSelect: (DayActivityType) -> Void
    let selectedActivity: DayActivityType?

    var body: some View {
        List(activities) { activity in
            makeButtonView(for: activity)
                .listRowBackground(Color.clear)
        }
    }
}

private extension DayActivitySelectionView {
    func makeButtonView(for activity: DayActivityType) -> some View {
        Button {
            onSelect(activity)
            if selectedActivity != nil {
                dismiss()
            }
        } label: {
            HStack {
                activity.image
                Text(activity.localizedTitle)
            }
        }
        .tint(activity.color)
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier("DayActivitySelectionButton.\(activity.rawValue)")
    }
}

#Preview("Доступны все варианты") {
    DayActivitySelectionView(
        onSelect: { _ in },
        selectedActivity: nil
    )
}

#Preview("Меняем тренировку") {
    DayActivitySelectionView(
        onSelect: { _ in },
        selectedActivity: .workout
    )
}
