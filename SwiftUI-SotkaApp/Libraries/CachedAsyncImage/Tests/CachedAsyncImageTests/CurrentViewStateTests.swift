@testable import CachedAsyncImage
import Testing

// swiftlint:disable:next banned_import - тесты кэша изображений работают с UIImage
import UIKit

@Suite("Тесты состояния загрузки изображения")
struct CurrentViewStateTests {
    @Test("Готовое состояние хранит переданное изображение")
    func hasUIImage() {
        let testImage = UIImage()
        let readyState = CurrentViewState.ready(testImage)
        #expect(readyState.uiImage === testImage)
    }

    @Test("Состояния без изображения возвращают nil", arguments: [CurrentViewState.initial, .loading, .error])
    func noImage(state: CurrentViewState) {
        #expect(state.uiImage == nil)
    }

    @Test("shouldLoad истинно только для начального состояния и ошибки")
    func shouldLoadProperty() {
        #expect(!CurrentViewState.loading.shouldLoad)
        #expect(!CurrentViewState.ready(UIImage()).shouldLoad)
        #expect(CurrentViewState.initial.shouldLoad)
        #expect(CurrentViewState.error.shouldLoad)
    }
}
