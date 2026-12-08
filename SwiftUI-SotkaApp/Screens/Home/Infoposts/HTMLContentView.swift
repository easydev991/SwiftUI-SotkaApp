import OSLog
import SwiftUI

// swiftlint:disable:next banned_import - UIViewRepresentable с WKWebView
import UIKit
import WebKit

/// Компонент для отображения HTML контента с использованием WKWebView
struct HTMLContentView: UIViewRepresentable, @preconcurrency Equatable {
    static func == (lhs: HTMLContentView, rhs: HTMLContentView) -> Bool {
        lhs.infopost == rhs.infopost && lhs.fontSize == rhs.fontSize
    }

    @Environment(YouTubeVideoService.self) private var youtubeService
    private let logger = Logger(
        subsystem: "SotkaApp",
        category: String(describing: HTMLContentView.self)
    )
    private let resourceManager = InfopostResourceManager()
    private let fontSize: FontSize
    private let infopost: Infopost
    @Binding private var showError: Bool
    @Binding private var currentError: InfopostError?
    private let onReachedEnd: () -> Void
    private var filename: String {
        infopost.filenameWithLanguage
    }

    init(
        infopost: Infopost,
        fontSize: FontSize,
        showError: Binding<Bool>,
        currentError: Binding<InfopostError?>,
        onReachedEnd: @escaping () -> Void
    ) {
        self.infopost = infopost
        self.fontSize = fontSize
        self._showError = showError
        self._currentError = currentError
        self.onReachedEnd = onReachedEnd
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        // Добавляем обработчик для логов из JavaScript
        configuration.userContentController.add(context.coordinator, name: "consoleLog")
        configuration.userContentController.add(context.coordinator, name: "consoleError")
        configuration.userContentController.add(context.coordinator, name: "consoleWarn")
        // Добавляем обработчик для отслеживания достижения конца контента
        configuration.userContentController.add(context.coordinator, name: "scrollReachedEnd")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.allowsLinkPreview = false

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        let reloadKey = "\(infopost.id)-\(filename)-\(fontSize.rawValue)"
        guard context.coordinator.shouldReloadContent(for: reloadKey, currentURL: webView.url) else {
            return
        }
        loadContent(in: webView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onReachedEnd: onReachedEnd)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        private let logger = Logger(
            subsystem: "SotkaApp",
            category: String(describing: Coordinator.self)
        )
        private let externalURLRouter: InfopostExternalURLRouter
        private let openExternalURL: (URL) -> Void
        private let onReachedEnd: () -> Void
        private var lastReloadKey: String?

        init(
            onReachedEnd: @escaping () -> Void,
            externalURLRouter: InfopostExternalURLRouter = .init(),
            openExternalURL: @escaping (URL) -> Void = { url in
                UIApplication.shared.open(url)
            }
        ) {
            self.onReachedEnd = onReachedEnd
            self.externalURLRouter = externalURLRouter
            self.openExternalURL = openExternalURL
        }

        func webView(_: WKWebView, didFinish _: WKNavigation!) {
            logger.debug("🌐 WKWebView загрузка завершена")
        }

        func webView(_: WKWebView, didFail _: WKNavigation!, withError error: Error) {
            logger.error("🌐 WKWebView ошибка загрузки: \(error.localizedDescription)")
        }

        func webView(_: WKWebView, didFailProvisionalNavigation _: WKNavigation!, withError error: Error) {
            logger.error("🌐 WKWebView ошибка предварительной загрузки: \(error.localizedDescription)")
        }

        func webView(
            _: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction
        ) async -> WKNavigationActionPolicy {
            logger.debug("🌐 Решение о навигации: \(navigationAction.request.url?.absoluteString ?? "nil")")
            return await navigationPolicy(for: navigationAction.request.url)
        }

        func webView(
            _: WKWebView,
            decidePolicyFor navigationResponse: WKNavigationResponse
        ) async -> WKNavigationResponsePolicy {
            logger.debug("🌐 Решение о навигационном ответе: \(navigationResponse.response.url?.absoluteString ?? "nil")")
            // Разрешаем все навигационные ответы
            return .allow
        }

        func userContentController(_: WKUserContentController, didReceive message: WKScriptMessage) {
            switch message.name {
            case "consoleLog", "consoleWarn", "consoleError":
                guard let messageBody = message.body as? [String: Any],
                      let logMessage = messageBody["message"] as? String else {
                    return
                }

                switch message.name {
                case "consoleLog":
                    logger.info("🟢 JS: \(logMessage)")
                case "consoleWarn":
                    logger.warning("🟡 JS: \(logMessage)")
                case "consoleError":
                    logger.error("🔴 JS: \(logMessage)")
                default:
                    logger.debug("🔵 JS: \(logMessage)")
                }

            case "scrollReachedEnd":
                logger.info("📜 JavaScript сообщает: достигнут конец контента")
                onReachedEnd()

            default:
                logger.debug("🔵 JS: неизвестное сообщение от \(message.name)")
            }
        }

        func navigationPolicy(for requestURL: URL?) async -> WKNavigationActionPolicy {
            if let requestURL, requestURL.isFileURL {
                logger.debug("🌐 Разрешаем навигацию к локальному файлу: \(requestURL.path)")
                return .allow
            }

            switch externalURLRouter.decision(for: requestURL) {
            case .allow:
                if let requestURL {
                    logger.debug("🌐 Внешняя ссылка: \(requestURL.absoluteString)")
                }
                return .allow
            case .cancel:
                logger.warning("🌐 Отменяем некорректную внешнюю ссылку: \(requestURL?.absoluteString ?? "nil")")
                return .cancel
            case let .openExternally(externalURL):
                await MainActor.run {
                    openExternalURL(externalURL)
                }
                logger.info("🌐 Открываем ссылку во внешнем браузере: \(externalURL.absoluteString)")
                return .cancel
            }
        }

        func shouldReloadContent(for key: String, currentURL: URL?) -> Bool {
            if currentURL == nil {
                lastReloadKey = key
                return true
            }

            if lastReloadKey == key {
                return false
            }

            lastReloadKey = key
            return true
        }
    }
}

extension HTMLContentView {
    /// Ошибки при загрузке инфопостов
    enum InfopostError: Error, LocalizedError {
        case fileNotFound(filename: String)
        case htmlProcessingFailed(filename: String)
        case resourceCopyFailed
        case unknownError

        var errorDescription: String? {
            switch self {
            case let .fileNotFound(filename):
                "Файл не найден: \(filename)"
            case let .htmlProcessingFailed(filename):
                "Ошибка обработки HTML: \(filename)"
            case .resourceCopyFailed:
                "Ошибка копирования ресурсов"
            case .unknownError:
                "Неизвестная ошибка"
            }
        }
    }
}

private extension HTMLContentView {
    func loadContent(in webView: WKWebView) {
        logger.info("🌐 Начинаем загрузку контента: \(filename)")

        // Создаем временную директорию для ресурсов
        guard let tempDirectory = resourceManager.createTempDirectory() else {
            let error = InfopostError.resourceCopyFailed
            showError(error)
            return
        }

        // Загружаем HTML файл из бандла
        guard let htmlFileURL = Bundle.main.url(forResource: filename, withExtension: "html") else {
            logger.error("❌ Файл не найден: \(filename).html в бандле")
            showError(InfopostError.htmlProcessingFailed(filename: filename))
            return
        }

        // Загружаем и обрабатываем HTML контент
        let processedHTML: String
        do {
            let htmlContent = try String(contentsOf: htmlFileURL, encoding: .utf8)
            let parser = InfopostParser(filename: filename, language: infopost.language)
            processedHTML = parser.prepareHTMLForDisplay(
                htmlContent,
                fontSize: fontSize,
                infopost: infopost,
                youtubeService: youtubeService
            )
        } catch {
            logger.error("❌ Ошибка загрузки HTML файла: \(error.localizedDescription)")
            showError(InfopostError.htmlProcessingFailed(filename: filename))
            return
        }

        // Копируем ресурсы и получаем финальный HTML
        let finalHTML = resourceManager.copyResources(to: tempDirectory, htmlContent: processedHTML)

        // Создаем временный HTML файл
        let tempHTMLFile = tempDirectory.appendingPathComponent("preview.html")

        do {
            try finalHTML.write(to: tempHTMLFile, atomically: true, encoding: .utf8)

            // Загружаем файл в WebView
            DispatchQueue.main.async {
                webView.loadFileURL(tempHTMLFile, allowingReadAccessTo: tempDirectory)
            }

            logger.debug("✅ Инфопост загружен: \(filename).html")
        } catch {
            logger.error("❌ Ошибка записи HTML файла: \(error.localizedDescription)")
            let infopostError = InfopostError.unknownError
            showError(infopostError)
        }
    }

    func showError(_ error: HTMLContentView.InfopostError) {
        logger.error("❌ Ошибка загрузки инфопоста: \(error.localizedDescription)")

        // Устанавливаем состояние для показа ошибки
        DispatchQueue.main.async {
            currentError = error
            showError = true
        }
    }
}
