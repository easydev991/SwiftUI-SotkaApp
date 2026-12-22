@testable import CachedAsyncImage
import Testing

// swiftlint:disable:next banned_import - тесты кэша изображений работают с UIImage
import UIKit

@Suite("Тесты кэша изображений")
struct ImageCacheServiceTests {
    @Test("Общий экземпляр кэша — синглтон")
    func sharedInstanceIsSingleton() {
        let instance1 = ImageCache.shared
        let instance2 = ImageCache.shared
        #expect(instance1 === instance2)
    }

    @Test("Сохраняет и возвращает изображение из кэша")
    func storeAndRetrieveImage() throws {
        let cache = ImageCache.shared
        let url = try #require(URL(string: "https://example.com/image_\(UUID())"))
        #expect(cache[url] == nil)
        let image = UIImage()
        cache[url] = image
        #expect(cache[url] === image)
    }

    @Test("Удаляет изображение при записи nil")
    func removeImageBySettingNil() throws {
        let cache = ImageCache.shared
        let url = try #require(URL(string: "https://example.com/image_\(UUID())"))
        let image = UIImage()
        cache[url] = image
        cache[url] = nil
        #expect(cache[url] == nil)
    }

    @Test("Перезаписывает существующее изображение в кэше")
    func overwriteExistingImage() throws {
        let cache = ImageCache.shared
        let url = try #require(URL(string: "https://example.com/image_\(UUID())"))
        let image1 = UIImage()
        let image2 = UIImage()
        cache[url] = image1
        cache[url] = image2
        #expect(cache[url] === image2)
    }
}
