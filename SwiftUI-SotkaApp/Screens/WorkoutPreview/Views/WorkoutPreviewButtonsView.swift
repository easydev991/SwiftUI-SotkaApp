import SWDesignSystem
import SwiftUI

struct WorkoutPreviewButtonsView: View {
    let isPassed: Bool
    let hasChanges: Bool
    let isWorkoutCompleted: Bool
    let onSave: () -> Void
    let onStartTraining: () -> Void
    /// Watch передаёт canStartTraining; iOS использует дефолт true (memberwise init).
    var canStartTraining = true

    var body: some View {
        if isWorkoutCompleted {
            workoutCompletedButtonsView
        } else if isPassed {
            passedDayButtonsView
        } else {
            notPassedDayButtonsView
        }
    }
}

private extension WorkoutPreviewButtonsView {
    var notPassedDayButtonsView: some View {
        VStack(spacing: 12) {
            Button(.workoutPreviewStartTraining, action: onStartTraining)
                .disabled(!canStartTraining)
                #if os(watchOS)
                .tint(Color.swAccent)
                .buttonStyle(.borderedProminent)
                #else
                .buttonStyle(SWButtonStyle(mode: .filled, size: .large))
                #endif
                .accessibilityIdentifier("WorkoutPreview.startTrainingButton")
            Button(.workoutPreviewSaveAsPassed, action: onSave)
                #if os(watchOS)
                    .tint(Color.swAccent)
                    .buttonStyle(.bordered)
                #else
                    .buttonStyle(SWButtonStyle(mode: .tinted, size: .large))
                    .accessibilityIdentifier("WorkoutPreview.saveAsPassedButton")
                #endif
        }
    }

    var passedDayButtonsView: some View {
        HStack(spacing: 12) {
            Button(.workoutPreviewSave, action: onSave)
                #if os(watchOS)
                    .tint(Color.swAccent)
                    .buttonStyle(.borderedProminent)
                #else
                    .buttonStyle(SWButtonStyle(mode: .filled, size: .large))
                #endif
                .disabled(!hasChanges)
                .accessibilityIdentifier("WorkoutPreview.saveButton")
            // Предупреждение: запланирована кнопка "Продолжить" - показывается только если тренировка была начата, но не завершена
        }
    }

    var workoutCompletedButtonsView: some View {
        Button(.workoutPreviewSave, action: onSave)
            #if os(watchOS)
                .tint(Color.swAccent)
                .buttonStyle(.borderedProminent)
            #else
                .buttonStyle(SWButtonStyle(mode: .filled, size: .large))
            #endif
            .accessibilityIdentifier("WorkoutPreview.saveButton")
    }
}

#if DEBUG
#Preview("Не пройденный день") {
    WorkoutPreviewButtonsView(
        isPassed: false,
        hasChanges: false,
        isWorkoutCompleted: false,
        onSave: {},
        onStartTraining: {}
    )
}

#Preview("Пройденный день без изменений") {
    WorkoutPreviewButtonsView(
        isPassed: true,
        hasChanges: false,
        isWorkoutCompleted: false,
        onSave: {},
        onStartTraining: {}
    )
}

#Preview("Пройденный день с изменениями") {
    WorkoutPreviewButtonsView(
        isPassed: true,
        hasChanges: true,
        isWorkoutCompleted: false,
        onSave: {},
        onStartTraining: {}
    )
}

#Preview("Тренировка завершена") {
    WorkoutPreviewButtonsView(
        isPassed: false,
        hasChanges: false,
        isWorkoutCompleted: true,
        onSave: {},
        onStartTraining: {}
    )
}
#endif
