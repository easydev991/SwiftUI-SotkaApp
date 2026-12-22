import OSLog

extension Logger {
    static let imageProcessor = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "SotkaApp",
        category: String(describing: ImageProcessor.self)
    )
}
