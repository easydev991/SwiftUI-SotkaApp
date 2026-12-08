import SwiftUI

/// Экран просмотра пользовательского упражнения
struct CustomExerciseScreen: View {
    @Environment(\.analyticsService) private var analytics
    @State private var isEditing = false
    let exercise: CustomExercise

    var body: some View {
        ScrollView {
            ZStack {
                if isEditing {
                    EditCustomExerciseScreen(oldItem: exercise) { isEditing = false }
                        .transition(
                            .move(edge: .trailing)
                                .combined(with: .scale)
                                .combined(with: .opacity)
                        )
                } else {
                    regularView
                        .transition(
                            .move(edge: .leading)
                                .combined(with: .scale)
                                .combined(with: .opacity)
                        )
                }
            }
            .animation(.default, value: isEditing)
            .navigationBarTitleDisplayMode(.inline)
        }
        .scrollBounceBehavior(.basedOnSize)
        .trackScreen(.customExercise)
    }

    private var regularView: some View {
        VStack(alignment: .leading, spacing: 20) {
            titleSectionView
            iconSectionView
            datesSectionView
            Spacer()
        }
        .padding()
        .navigationTitle(.exercise)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(.edit) {
                    analytics.log(.userAction(action: .editExercise(
                        exerciseId: exercise.id
                    ))
                    )
                    isEditing.toggle()
                }
                .accessibilityIdentifier("editButton")
            }
        }
    }

    private var titleSectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            makeSectionHeaderView("Exercise name")
            Text(exercise.name)
                .font(.title2)
                .fontWeight(.medium)
        }
        .accessibilityElement()
        .accessibilityLabel(.exerciseName)
        .accessibilityValue(exercise.name)
    }

    private var iconSectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            makeSectionHeaderView(String(localized: .icon))
            exercise.image
                .resizable().scaledToFit()
                .frame(width: 64, height: 64)
                .padding(16)
                .clipShape(.rect(cornerRadius: 12))
        }
        .accessibilityElement()
        .accessibilityLabel(.exerciseIcon)
    }

    private var datesSectionView: some View {
        VStack(alignment: .leading, spacing: 12) {
            makeSectionHeaderView(String(localized: .dates))
            VStack(alignment: .leading, spacing: 8) {
                makeDateRowView(label: String(localized: .created), date: exercise.createDate)
                makeDateRowView(label: String(localized: .modified), date: exercise.modifyDate)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(.exerciseDates)
    }
}

private extension CustomExerciseScreen {
    func makeSectionHeaderView(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.secondary)
    }

    func makeDateRowView(label: String, date: Date) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(date, format: .dateTime.day().month(.abbreviated).year().hour().minute())
                .fontWeight(.medium)
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        CustomExerciseScreen(exercise: CustomExercise(
            id: "test",
            name: "Test Exercise",
            imageId: 1,
            createDate: .now,
            modifyDate: .now
        ))
    }
}
#endif
