import Foundation
@testable import SwiftUI_SotkaApp
import Testing

extension AllInfopostsTests {
    @Suite("Ошибки инфопостов")
    struct InfopostErrorTests {
        private typealias SUT = HTMLContentView.InfopostError
        @Test("Ошибка файла не найден возвращает описание с именем файла")
        func fileNotFoundError() throws {
            let error = SUT.fileNotFound(filename: "test.html")
            let description = try #require(error.errorDescription)
            #expect(description == "Файл не найден: test.html")
        }

        @Test("Ошибка обработки HTML возвращает описание с именем файла")
        func htmlProcessingFailedError() throws {
            let error = SUT.htmlProcessingFailed(filename: "test.html")
            let description = try #require(error.errorDescription)
            #expect(description == "Ошибка обработки HTML: test.html")
        }

        @Test("Ошибка копирования ресурсов возвращает своё описание")
        func resourceCopyFailedError() throws {
            let error = SUT.resourceCopyFailed
            let description = try #require(error.errorDescription)
            #expect(description == "Ошибка копирования ресурсов")
        }

        @Test("Неизвестная ошибка возвращает своё описание")
        func unknownError() throws {
            let error = SUT.unknownError
            let description = try #require(error.errorDescription)
            #expect(description == "Неизвестная ошибка")
        }
    }
}
