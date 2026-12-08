import Foundation
@testable import SwiftUI_SotkaApp
import Testing

@Suite("Тип выполнения упражнения")
struct ExerciseExecutionTypeTests {
    @Test("ExerciseExecutionType имеет правильные rawValue")
    func exerciseExecutionTypeRawValues() {
        #expect(ExerciseExecutionType.cycles.rawValue == 0)
        #expect(ExerciseExecutionType.sets.rawValue == 1)
        #expect(ExerciseExecutionType.turbo.rawValue == 2)
    }
}
