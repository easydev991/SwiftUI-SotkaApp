# Запуск тестов

## Только xcode MCP

Точечный запуск — основной рабочий цикл агента:

0. **`workspaceIdentifier` обязателен в каждом вызове** — идентификатор вида `workspace-…` из ответа `XcodeListWorkspaces` (или из текста ошибки). В сессии может быть открыто несколько проектов: без параметра вызов падает, а угаданный идентификатор может переключить схему в чужом проекте. Активная схема привязана к сессии workspace и не переживает переоткрытие workspace/перезапуск Xcode — в каждой новой сессии получай идентификатор заново.
1. **`GetTestList`** — список доступных тестов активного тест-плана (до 100 инлайн, полный список в файле). Grep по `TEST_IDENTIFIER` / `TEST_FILE_PATH` / `TEST_TARGET`.
2. **`RunSomeTests`** — запуск 1–2 конкретных тестов по идентификаторам:

```json
{ "workspaceIdentifier": "workspace-…",
  "tests": [
    { "targetName": "SwiftUI-SotkaAppTests",
      "testIdentifier": "ReviewManagerTests/setsPendingOnFirstMilestone()" }
] }
```

3. **`RunAllTests`** — полный прогон, один раз в конце работы. Не гоняй его итеративно.
4. Упавший тест → **`GetConsoleOutput`** (можно с `pattern` по тексту ошибки и `contextLines`) — читай вывод, не перезапускай.

Правило «один прогон → один отчёт»: `.agents/rules/test-execution.md`.

## Без fallback на shell

- **Ошибка вызова MCP** (инструмент есть, вызов упал) — не повод для fallback: исправь команду и повтори. Прямые shell-команды `xcodebuild`/`swift test` и make-цели для тестов запрещены.
- Если самого инструмента нет в списке MCP-инструментов сессии — сообщи пользователю.

## Watch-тесты

Тоже через xcode MCP (проверено end-to-end):

1. `XcodeSwitchScheme("SotkaWatch Watch AppTests", workspaceIdentifier)` — план `SotkaWatch-UnitTests` активируется сам, destination — существующий watch-симулятор.
2. `GetTestList` → `RunSomeTests` по 1–2 идентификаторам; полный план — `RunAllTests` один раз в конце.
3. Первый ран на холодной сборке «молчит» минуты без вывода — это сборка, не повисание; живость проверяй `GetBuildLog` (`buildIsRunning: true`).

## Тест-таргеты и планы

| Таргет | Тип | Фреймворк | Тест-план |
|---|---|---|---|
| `SwiftUI-SotkaAppTests` | unit, iOS | Swift Testing | `SwiftUI-SotkaAppTests/SwiftUI-SotkaAppTests.xctestplan` |
| `SwiftUI-SotkaAppUITests` | UI, iOS | XCTest | `SwiftUI-SotkaAppUITests/SwiftUI-SotkaAppUITests.xctestplan` |
| `SotkaWatch Watch AppTests` | unit, watchOS | Swift Testing | `SotkaWatch Watch AppTests/SotkaWatch-UnitTests.xctestplan` |

## Что запускать когда

| Ситуация | Действие |
|---|---|
| Проверка одного теста после правки | `RunSomeTests` по его идентификатору |
| Разбор падения | `GetConsoleOutput` → чтение, без перезапуска |
| Готовая пачка правок | Один `RunAllTests`, один отчёт |
| Изменения в watch-таргете | Схема `SotkaWatch Watch AppTests` → `RunSomeTests`/`RunAllTests` |
| Изменения UI-флоу | UI-тесты: XCTest, приложение запускается с аргументом `UITest` |
