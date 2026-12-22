import SWDesignSystem
import SwiftUI

struct WorkoutExerciseEditorRowView: View {
    enum WorkoutExerciseEditorRowMode {
        case removable
        case addable

        var systemImageName: String {
            switch self {
            case .removable: "minus"
            case .addable: "plus"
            }
        }
    }

    let image: Image
    let title: String
    let mode: WorkoutExerciseEditorRowMode
    let onAction: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            actionButtonView
            ActivityRowView(
                image: image,
                title: title,
                count: nil
            )
            dragHandleView
        }
    }
}

private extension WorkoutExerciseEditorRowView {
    var actionButtonView: some View {
        Button(
            role: mode == .removable ? .destructive : nil,
            action: onAction
        ) {
            Image(systemName: mode.systemImageName)
                .symbolVariant(.circle.fill)
                .foregroundStyle(mode == .removable ? .red : .swAccent)
                .font(.title3)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    var dragHandleView: some View {
        #if !os(watchOS)
        if mode == .removable {
            Image(systemName: "line.3.horizontal")
                .foregroundStyle(.secondary)
                .font(.body)
        }
        #endif
    }
}

#if DEBUG
#Preview("Removable mode") {
    WorkoutExerciseEditorRowView(
        image: ExerciseType.pullups.image,
        title: ExerciseType.pullups.localizedTitle,
        mode: .removable,
        onAction: {}
    )
}

#Preview("Addable mode") {
    WorkoutExerciseEditorRowView(
        image: ExerciseType.pushups.image,
        title: ExerciseType.pushups.localizedTitle,
        mode: .addable,
        onAction: {}
    )
}
#endif
