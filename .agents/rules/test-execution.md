# Запуск тестов: один прогон → один отчёт

1. **Один прогон → один отчёт.** Повторные полные запуски тест-планов ради перечитывания вывода ЗАПРЕЩЕНЫ. Перечитывай вывод через xcode MCP (`GetConsoleOutput`, `GetBuildLog`) или логи сборки.
2. **Сначала точечно.** Для итераций используй xcode MCP `RunSomeTests` с конкретными идентификаторами тестов (список — `GetTestList`). Полный тест-план (`RunAllTests`) — один раз в конце при широких изменениях.
3. **Тест-планы и их назначение:**
   - iOS unit: `SwiftUI-SotkaAppTests/SwiftUI-SotkaAppTests.xctestplan`
   - iOS UI: `SwiftUI-SotkaAppUITests/SwiftUI-SotkaAppUITests.xctestplan`
   - watchOS: `SotkaWatch Watch AppTests/SotkaWatch-UnitTests.xctestplan`

   Не переключай активный тест-план без необходимости.
4. **Watch-тесты медленные** и требуют отдельный watch-симулятор: запускай их только при изменениях в watch-таргете.
5. **Во всех вызовах xcode MCP явно передавай `workspaceIdentifier`** — идентификатор вида `workspace-…` из ответа `XcodeListWorkspaces` (или из текста ошибки). Без него вызов падает при нескольких открытых проектах, а угаданный идентификатор может переключить схему в чужом проекте.
6. **Ошибка вызова MCP — не повод для fallback:** исправь команду и повтори. Прямые shell-команды `xcodebuild`/`swift test` и make-цели для тестов запрещены, включая watch-тесты: для них переключи схему `XcodeSwitchScheme("SotkaWatch Watch AppTests")` (план `SotkaWatch-UnitTests`) и запускай через `RunSomeTests`/`RunAllTests` — только при изменениях watch-таргета. Долгая «тишина» при первом ране — норма (холодная сборка), не прерывай.
7. **UI-тесты** зависят от launch-аргумента `UITest` и DEBUG-бутстрапа (`ScreenshotDemoData` демо-данные + офлайн-логин).
