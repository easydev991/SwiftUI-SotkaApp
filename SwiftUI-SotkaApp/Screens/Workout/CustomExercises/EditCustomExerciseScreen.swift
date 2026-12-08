import OSLog
import SWDesignSystem
import SwiftData
import SwiftUI
import SWUtils

/// Универсальный экран для создания и редактирования пользовательского упражнения
@MainActor
struct EditCustomExerciseScreen: View {
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "SotkaApp",
        category: String(describing: EditCustomExerciseScreen.self)
    )
    @Environment(\.modelContext) private var modelContext
    @Environment(\.analyticsService) private var analytics
    @Environment(CustomExercisesService.self) private var customExercisesService
    @Query private var allExercises: [CustomExercise]
    @State private var exerciseName = ""
    @State private var selectedImageId: Int = -1
    @FocusState private var isFirstFieldFocused
    @State private var isSaving = false
    private let oldItem: CustomExercise?
    private let closeAction: () -> Void

    init(
        oldItem: CustomExercise? = nil,
        closeAction: @escaping () -> Void
    ) {
        self.oldItem = oldItem
        self.closeAction = closeAction
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            exerciseNameSectionView
            iconSectionView
            Spacer()
        }
        .padding()
        .navigationTitle(.exercise)
        .navigationBarBackButtonHidden(oldItem != nil)
        .navigationBarTitleDisplayMode(.inline)
        .trackScreen(.editCustomExercise)
        .onAppear {
            if let oldItem {
                exerciseName = oldItem.name
                selectedImageId = oldItem.imageId
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(backButtonTitle) {
                    isFirstFieldFocused = false
                    closeAction()
                }
                .accessibilityIdentifier(backButtonAccessibilityIdentifier)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(.save) {
                    save()
                }
                .disabled(!canSave)
                .accessibilityIdentifier("saveExerciseNavButton")
            }
        }
        .loadingOverlay(if: isSaving)
    }

    private var exerciseNameSectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(.exerciseName)
                .font(.headline)
                .foregroundStyle(.secondary)

            TextField(String(localized: .enterExerciseName), text: $exerciseName)
                .textFieldStyle(.roundedBorder)
                .focused($isFirstFieldFocused)
                .onAppear { isFirstFieldFocused = true }
        }
        .accessibilityElement()
        .accessibilityLabel(.exerciseName)
        .accessibilityValue(exerciseName)
    }

    private var iconSectionView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(.chooseIcon)
                .font(.headline)
                .foregroundStyle(.secondary)

            LazyVGrid(
                columns: [
                    .init(
                        .adaptive(minimum: 40),
                        spacing: 16,
                        alignment: .leading
                    )
                ],
                spacing: 16
            ) {
                ForEach(
                    ExerciseType.CustomType.allCases,
                    id: \.rawValue,
                    content: makeIconButtonView
                )
            }
        }
        .accessibilityElement()
        .accessibilityLabel(.exerciseIcon)
    }

    private var backButtonTitle: String {
        oldItem == nil
            ? String(localized: .close)
            : String(localized: .cancel)
    }

    private var backButtonAccessibilityIdentifier: String {
        oldItem == nil ? "closeButton" : "cancelButton"
    }

    private var isDuplicate: Bool {
        allExercises.contains { exercise in
            exercise.id != oldItem?.id && exercise.name.localizedCaseInsensitiveCompare(exerciseName) == .orderedSame
        }
    }

    private var canSave: Bool {
        let isNameEmpty = exerciseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return if let oldItem {
            !isNameEmpty
                && !isDuplicate
                && (exerciseName != oldItem.name || selectedImageId != oldItem.imageId)
        } else {
            !isNameEmpty && selectedImageId != -1 && !isDuplicate
        }
    }

    private func save() {
        isSaving = true
        if let oldItem {
            analytics.log(.userAction(action: .editExercise(exerciseId: oldItem.id)))
            updateExercise(oldItem)
        } else {
            analytics.log(.userAction(action: .createExercise))
            customExercisesService.createCustomExercise(
                name: exerciseName,
                imageId: selectedImageId,
                context: modelContext
            )
        }
        isSaving = false
        closeAction()
    }

    private func updateExercise(_ exercise: CustomExercise) {
        exercise.name = exerciseName
        exercise.imageId = selectedImageId
        do {
            try customExercisesService.markCustomExerciseAsModified(
                exercise,
                context: modelContext
            )
        } catch {
            analytics.log(.appError(kind: .customExerciseSaveFailed, error: error))
            logger.error("Ошибка сохранения обновления упражнения: \(error)")
        }
    }
}

extension EditCustomExerciseScreen {
    struct Model {
        var exerciseName = ""
        var selectedImageId: Int = -1

        var canSaveExercise: Bool {
            !exerciseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedImageId != -1
        }
    }
}

private extension EditCustomExerciseScreen {
    func makeIconButtonView(for customType: ExerciseType.CustomType) -> some View {
        let isSelected = selectedImageId == customType.rawValue
        return Button {
            withAnimation {
                selectedImageId = customType.rawValue
            }
            analytics.log(
                .userAction(
                    action: .selectExerciseIcon(
                        iconName: String(customType.rawValue),
                        exerciseId: oldItem?.id ?? "new_exercise"
                    )
                )
            )
        } label: {
            customType.image
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            isSelected ? Color.swAccent : .swSeparators,
                            lineWidth: isSelected ? 2 : 1
                        )
                )
        }
        .disabled(isSelected)
    }
}

#if DEBUG
#Preview("Create") {
    NavigationStack {
        EditCustomExerciseScreen {}
            .modelContainer(PreviewModelContainer.make(with: User(id: 1)))
            .environment(CustomExercisesService())
    }
}

#Preview("Edit") {
    NavigationStack {
        EditCustomExerciseScreen(
            oldItem: .init(
                id: "test",
                name: "Test Exercise",
                imageId: 1,
                createDate: .now,
                modifyDate: .now
            ),
            closeAction: {}
        )
        .modelContainer(PreviewModelContainer.make(with: User(id: 1)))
        .environment(CustomExercisesService())
    }
}
#endif
