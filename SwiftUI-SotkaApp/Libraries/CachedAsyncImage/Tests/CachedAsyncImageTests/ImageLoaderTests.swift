@testable import CachedAsyncImage
import Testing

// swiftlint:disable:next banned_import - тесты кэша изображений работают с UIImage
import UIKit

@Suite("Тесты загрузчика изображений")
struct ImageLoaderTests {
    private let cache = MockCache()

    @Test("Кэш возвращает nil для невалидного URL")
    func cachedImageShouldReturnNilForInvalidURL() {
        let loader = ImageLoader(cache: cache)
        #expect(loader.getCachedImage(for: nil) == nil)
    }

    @Test("Кэш возвращает сохранённое изображение")
    func cachedImageShouldReturnCachedValue() throws {
        let url = try #require(URL(string: "https://example.com/image"))
        let image = UIImage()
        cache[url] = image
        let loader = ImageLoader(cache: cache)
        #expect(loader.getCachedImage(for: url) == image)
    }

    @Test("Не загружает повторно, если изображение в кэше")
    func shouldNotLoadWhenCached() async throws {
        let url = try #require(URL(string: "https://example.com/image"))
        let image = UIImage()
        cache[url] = image
        let loader = ImageLoader(cache: cache)
        let result = try await loader.loadImage(for: url)
        #expect(result == image)
    }
}

private final class MockCache: ImageCacheProtocol, @unchecked Sendable {
    var storage = [URL: UIImage]()

    subscript(key: URL) -> UIImage? {
        get { storage[key] }
        set { storage[key] = newValue }
    }
}
