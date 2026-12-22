@MainActor
protocol AuthHelper: AnyObject, Sendable {
    /// Статус авторизации
    var isAuthorized: Bool { get }
    /// Логаут с удалением всех данных пользователя
    func triggerLogout()
    /// Офлайн-авторизация без серверных кредов
    func performOfflineLogin()
}
