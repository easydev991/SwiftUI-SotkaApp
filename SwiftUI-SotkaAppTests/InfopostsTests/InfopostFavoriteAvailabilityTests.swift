import Foundation
@testable import SwiftUI_SotkaApp
import Testing

extension AllInfopostsTests {
    @Suite("Доступность избранного у инфопостов")
    struct InfopostFavoriteAvailabilityTests {
        // MARK: - Тесты для isFavoriteAvailable в инициализаторе

        @Test("По умолчанию добавление в избранное доступно")
        func initWithDefaultIsFavoriteAvailable() {
            // Arrange & Act
            let infopost = Infopost(
                id: "test",
                title: "Test",
                content: "Test content",
                section: .base,
                language: "ru"
            )

            // Assert
            #expect(infopost.isFavoriteAvailable)
        }

        @Test("Инициализатор сохраняет переданный запрет избранного")
        func initWithCustomIsFavoriteAvailable() {
            // Arrange & Act
            let infopost = Infopost(
                id: "test",
                title: "Test",
                content: "Test content",
                section: .base,
                language: "ru",
                isFavoriteAvailable: false
            )

            // Assert
            #expect(!infopost.isFavoriteAvailable)
        }

        // MARK: - Тесты для логики isFavoriteAvailable в методе from

        @Test("Файл about создаёт пост с запретом избранного")
        func fromMethodWithAboutFilename() {
            // Arrange
            let filename = "about"
            let title = "About the program"
            let content = "About content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "about")
            #expect(!infopost.isFavoriteAvailable)
            #expect(infopost.title == "About the program")
            #expect(infopost.section == .preparation)
        }

        @Test("Обычный дневной файл разрешает избранное")
        func fromMethodWithRegularDayFilename() {
            // Arrange
            let filename = "d1"
            let title = "Day 1"
            let content = "Day 1 content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "d1")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.dayNumber == 1)
            #expect(infopost.section == .base)
        }

        @Test("Файл aims создаёт подготовительный пост с избранным")
        func fromMethodWithAimsFilename() {
            // Arrange
            let filename = "aims"
            let title = "Aims"
            let content = "Aims content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "aims")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.dayNumber == nil)
            #expect(infopost.section == .preparation)
        }

        @Test("Файл organiz создаёт подготовительный пост с избранным")
        func fromMethodWithOrganizFilename() {
            // Arrange
            let filename = "organiz"
            let title = "Organization"
            let content = "Organization content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "organiz")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.dayNumber == nil)
            #expect(infopost.section == .preparation)
        }

        @Test("Файл d0-women создаёт женский подготовительный пост")
        func fromMethodWithWomenFilename() {
            // Arrange
            let filename = "d0-women"
            let title = "Day 0 for women"
            let content = "Day 0 content for women"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "d0-women")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.dayNumber == nil)
            #expect(infopost.gender == .female)
            #expect(infopost.section == .preparation)
        }

        // MARK: - Тесты для различных типов файлов

        @Test("Файл d50 относится к продвинутой секции")
        func fromMethodWithAdvancedDayFilename() {
            // Arrange
            let filename = "d50"
            let title = "Day 50"
            let content = "Day 50 content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "d50")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.dayNumber == 50)
            #expect(infopost.section == .advanced)
        }

        @Test("Файл d95 относится к турбо секции")
        func fromMethodWithTurboDayFilename() {
            // Arrange
            let filename = "d95"
            let title = "Day 95"
            let content = "Day 95 content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "d95")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.dayNumber == 95)
            #expect(infopost.section == .turbo)
        }

        @Test("Файл d100 относится к завершающей секции")
        func fromMethodWithConclusionDayFilename() {
            // Arrange
            let filename = "d100"
            let title = "Day 100"
            let content = "Day 100 content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "d100")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.dayNumber == 100)
            #expect(infopost.section == .conclusion)
        }

        // MARK: - Тесты для граничных случаев

        @Test("Пустое имя файла даёт подготовительную секцию")
        func fromMethodWithEmptyFilename() {
            // Arrange
            let filename = ""
            let title = "Empty"
            let content = "Empty content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "")
            #expect(infopost.isFavoriteAvailable)
            #expect(infopost.section == .preparation)
        }

        @Test("Имя файла с префиксом about запрещает избранное")
        func fromMethodWithAboutLikeFilename() {
            // Arrange
            let filename = "about-something"
            let title = "About something"
            let content = "About something content"
            let language = "ru"

            // Act
            let infopost = Infopost(
                filename: filename,
                title: title,
                content: content,
                language: language
            )

            // Assert
            #expect(infopost.id == "about-something")
            #expect(!infopost.isFavoriteAvailable)
            #expect(infopost.section == .preparation)
        }

        @MainActor
        @Test("Загруженный пост about запрещает избранное", arguments: ["ru", "en"])
        func loadAboutInfopostMethod(language: String) throws {
            // Arrange
            let service = InfopostsService(
                language: language,
                analytics: AnalyticsService(providers: [NoopAnalyticsProvider()])
            )

            // Act
            let infopost = service.loadAboutInfopost()

            // Assert
            let loadedInfopost = try #require(infopost, "Файл about_\(language).html должен существовать в проекте")
            #expect(loadedInfopost.id == "about")
            #expect(!loadedInfopost.isFavoriteAvailable)
            #expect(loadedInfopost.language == language)
            #expect(loadedInfopost.section == .preparation)
        }
    }
}
