import SwiftUI

struct DayActivityContentView: View {
    let activity: DayActivity

    var body: some View {
        ZStack {
            if let activityType = activity.activityType {
                switch activityType {
                case .workout:
                    DayActivityTrainingView(activity: activity)
                case .rest, .stretch, .sick:
                    ActivityRowView(
                        image: activityType.image,
                        title: activityType.localizedTitle
                    )
                }
            }
        }
        .animation(.default, value: activity.activityType)
    }
}

#if DEBUG
#Preview("Тренировка", traits: .sizeThatFitsLayout) {
    DayActivityContentView(
        activity: User.preview.activitiesByDay[7] ?? DayActivity(
            day: 7,
            activityTypeRaw: DayActivityType.rest.rawValue,
            createDate: .now,
            modifyDate: .now
        )
    )
    .modelContainer(PreviewModelContainer.make(with: .preview))
}
#endif
