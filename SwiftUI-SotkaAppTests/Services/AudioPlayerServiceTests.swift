import Foundation
@testable import SwiftUI_SotkaApp
import Testing

@MainActor
@Suite("Сервис воспроизведения аудио")
struct AudioPlayerServiceTests {
    @Test("Метод play должен возвращать false до настройки звука")
    func playReturnsFalseBeforeSetup() {
        let manager = AudioPlayerManager()
        let result = manager.play()
        #expect(!result)
    }
}
