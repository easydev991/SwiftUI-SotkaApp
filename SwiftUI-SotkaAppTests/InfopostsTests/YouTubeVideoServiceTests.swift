@testable import SwiftUI_SotkaApp
import Testing

extension AllInfopostsTests {
    /// Тесты для YouTubeVideoService
    @MainActor
    @Suite("Тесты YouTubeVideoService")
    struct YouTubeVideoServiceTests {
        private let youtubeService = YouTubeVideoService(
            analytics: AnalyticsService(providers: [NoopAnalyticsProvider()])
        )

        @Test("Загружает список видео из файла")
        func loadVideos() throws {
            // Given & When
            let videos = try youtubeService.loadVideos()

            // Then
            #expect(!videos.isEmpty)
            #expect(videos.count == 100)

            // Проверяем первое видео
            let firstVideo = try #require(videos.first)
            #expect(firstVideo.dayNumber == 1)
            #expect(firstVideo.url.contains("youtube.com"))
        }

        @Test("Возвращает видео для валидного дня")
        func getVideoForValidDay() throws {
            // Given
            let dayNumber = 1

            // When
            let video = try youtubeService.getVideo(for: dayNumber)

            // Then
            let videoValue = try #require(video)
            #expect(videoValue.dayNumber == dayNumber)
            #expect(videoValue.url.contains("youtube.com"))
            #expect(!videoValue.title.isEmpty)
            #expect(videoValue.title != "#моястодневка от Антона Кучумова")
        }

        @Test("Возвращает nil для невалидного дня")
        func getVideoForInvalidDay() throws {
            // Given
            let dayNumber = 101 // Несуществующий день

            // When
            let video = try youtubeService.getVideo(for: dayNumber)

            // Then
            #expect(video == nil)
        }

        @Test("Подтверждает наличие видео для валидного дня")
        func hasVideoForValidDay() throws {
            // Given
            let dayNumber = 1

            // When
            let hasVideo = try youtubeService.hasVideo(for: dayNumber)

            // Then
            #expect(hasVideo)
        }

        @Test("Отрицает наличие видео для невалидного дня")
        func hasVideoForInvalidDay() throws {
            // Given
            let dayNumber = 101 // Несуществующий день

            // When
            let hasVideo = try youtubeService.hasVideo(for: dayNumber)

            // Then
            #expect(!hasVideo)
        }

        @Test("Сохраняет порядок видео из файла")
        func videoOrder() throws {
            // Given & When
            let videos = try youtubeService.loadVideos()

            // Then
            for (index, video) in videos.enumerated() {
                #expect(video.dayNumber == index + 1)
            }
        }

        @Test("Формирует корректные URL видео")
        func videoURLs() throws {
            // Given & When
            let videos = try youtubeService.loadVideos()

            // Then
            for video in videos {
                #expect(video.url.contains("youtube.com"))
                #expect(video.url.contains("embed"))
            }
        }

        @Test("Загруженные видео содержат заголовки из локального JSON")
        func loadVideosContainsTitlesFromLocalJSON() throws {
            // Given & When
            let videos = try youtubeService.loadVideos()

            // Then
            #expect(videos.contains(where: { !$0.title.isEmpty }))
        }

        @Test("Заголовок дня использует найденное название видео")
        func dayDisplayTitleUsesResolvedVideoTitleWhenAvailable() {
            // Given
            let video = YouTubeVideo(dayNumber: 1, url: "https://www.youtube.com/embed/test", title: "Resolved title")

            // When
            let displayTitle = youtubeService.dayDisplayTitle(for: video)

            // Then
            #expect(displayTitle == "Resolved title")
        }

        @Test("Заголовок дня откатывается к запасному при пустом названии")
        func dayDisplayTitleFallsBackWhenVideoTitleIsEmpty() {
            // Given
            let video = YouTubeVideo(dayNumber: 1, url: "https://www.youtube.com/embed/test", title: "")

            // When
            let displayTitle = youtubeService.dayDisplayTitle(for: video)

            // Then
            #expect(displayTitle == YouTubeVideoService.dayTitleFallback)
        }

        @Test("Кэширует загруженные видео")
        func caching() throws {
            // Given
            let firstLoad = try youtubeService.loadVideos()

            // When
            let secondLoad = try youtubeService.loadVideos()

            // Then
            #expect(firstLoad.count == secondLoad.count)
            let firstVideo = try #require(firstLoad.first)
            let secondVideo = try #require(secondLoad.first)
            #expect(firstVideo.url == secondVideo.url)
        }
    }
}
