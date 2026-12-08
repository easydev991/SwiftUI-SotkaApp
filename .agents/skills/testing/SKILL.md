---
name: testing
description: Экспертные правила тестирования iOS/watchOS-приложения на SwiftUI + SwiftData + Observation (MVVM @Observable). Использовать при написании новых unit-тестов, рефакторинге существующих, отладке flaky-тестов, изоляции SwiftData/UserDefaults в тестах, написании и переиспользовании моков, точечном запуске тестов через xcode MCP (workspaceIdentifier → GetTestList → RunSomeTests). Unit-тесты — только Swift Testing (@Test, #expect, #require); UI-тесты — XCTest с launch-аргументом UITest.
---

# Тестирование: unit-тесты на Swift Testing

## When to use

- Пишешь новый unit-тест для сервиса, ViewModel или модели
- Рефакторишь существующий тест под стандарты проекта
- Отлаживаешь упавший или flaky-тест
- Настраиваешь изоляцию SwiftData (in-memory container) или UserDefaults
- Создаёшь мок или ищешь готовый в `SwiftUI-SotkaAppTests/Mocks/`
- Запускаешь тесты через xcode MCP и не уверен в параметрах вызова

## Agent behavior contract

1. **Unit-тесты — только Swift Testing, без XCTest**: проверяется линтом (`make check`).
2. **Русские описания обязательно**: `@Test("Должен возвращать пустой массив при отсутствии данных")` и `@Suite("Тесты ReviewManager eligibility и координации")`.
3. **Без force unwrap — нигде, включая тесты**: проверяется линтом (`make check`); в тестах опционал разворачивай через `try #require(optionalValue)` (`throws` на функции).
4. **`throws`/`async` только по необходимости**: есть `try` → `throws`; нет — без него. Есть `await` → `async`; нет — без него.
5. **SwiftData — только in-memory**: `ModelConfiguration(isStoredInMemoryOnly: true)`. Тест никогда не пишет в реальный стор. Образец: `ReviewManagerTests.makeContainer()`. Единственное исключение — тесты миграции `SwiftDataMigrationTests.swift`: они намеренно открывают временный стор **на диске** (`ModelConfiguration("Migration…", schema:…, url: storeURL)` — миграция работает только с файловым URL), файл создаётся в `TemporaryDirectory` и удаляется в конце теста; правило линтера `swiftdata_not_in_memory_in_tests` для этого файла выключено фильтром пути в `.swiftlint.yml`.
6. **UserDefaults — только изолированный**: `try MockUserDefaults.create()` (UUID-suite на тест); `UserDefaults.standard` проверяется линтом (`make check`).
7. **Моки — из `SwiftUI-SotkaAppTests/Mocks/`** (`MockUserDefaults`, `MockStatusManager`, `MockReviewEventReporter`): проверяется линтом (`make check`). Новые создавай только если готового нет.
8. **TDD: тест раньше реализации** — красный → зелёный → рефакторинг (`.agents/rules/test-driven-development.md`).
9. **Запуск — только xcode MCP**: во всех вызовах явно передавай `workspaceIdentifier` (идентификатор вида `workspace-…` из `XcodeListWorkspaces` или текста ошибки) → `GetTestList` → `RunSomeTests` по 1–2 идентификаторам. Полный прогон (`RunAllTests`) — один раз в конце. Правило «один прогон → один отчёт»: `.agents/rules/test-execution.md`. Ошибка вызова MCP — не повод для fallback: исправь команду и повтори; shell-`xcodebuild` для тестов запрещён.
10. **Watch-тесты — тоже xcode MCP**: `XcodeSwitchScheme("SotkaWatch Watch AppTests")` (план `SotkaWatch-UnitTests`, destination — watch-симулятор выберется сам) → `GetTestList` → `RunSomeTests`/`RunAllTests`. Только при изменениях watch-таргета. Первый ран на холодной сборке «молчит» минуты — норма.
11. **UI-тесты — отдельная тема**: XCTest + launch-аргумент `UITest`; DEBUG-бутстрап сидит демо-данными (`ScreenshotDemoData`). Сюда не смешивать.
12. **Без сети в тестах**: проект офлайн-first, сервер закрыт — только моки и локальные сторы.

## First 60 seconds (triage)

При правке или отладке тестов, в таком порядке:

1. Открой существующий тест-файл рядом с тестируемым кодом как образец (см. «Routing map»).
2. `GetTestList` — найди идентификаторы нужных тестов (grep по `TEST_IDENTIFIER`, `TEST_FILE_PATH`).
3. `RunSomeTests` по 1–2 идентификаторам — точечная проверка гипотезы.
4. Тест упал → **читай вывод** (`GetConsoleOutput` с `pattern` по сообщению ошибки), не перезапускай вслепую. Один прогон → один отчёт.
5. Локально воспроизводишь паттерн из соседнего зелёного теста, правишь, перезапускаешь только затронутые тесты.
6. В конце — один полный прогон и один отчёт.

## Анатомия тест-файла

Новый тест-файл создавай скаффолдом: `python3 scripts/new_test.py --type <Тип> --title "Русское название" --target ios|watch` (опционально `--aspect`, `--dir`, `--main-actor`, `--dry-run`). Каталоги таргетов — synchronized groups: файл на диске попадает в таргет без правки pbxproj.

Канонический скелет (как в `ReviewManagerTests.swift`):

```swift
import Foundation
import SwiftData            // если нужен ModelContainer
@testable import SwiftUI_SotkaApp
import Testing

@Suite("Тесты <Что тестируем> — <аспект>")
@MainActor                  // для ViewModel/сервисов с MainActor-состоянием
struct FooTests {
    private func makeContainer() throws -> ModelContainer { ... }   // in-memory
    private func makeSUT(...) throws -> (Sut, Mock, ...) { ... }     // фабрика SUT

    @Test("Русское описание поведения")
    func doesThing() async throws {
        let (sut, ...) = try makeSUT(...)
        // act
        let value = try #require(sut.result)
        #expect(value == expected)
    }
}
```

- Один файл — один тестируемый тип; группировка по аспектам — отдельные файлы (`WorkoutPreviewViewModelUpdatePlannedCountTests.swift` и т.п.), общий `@Suite`-заглушка допустима (`WorkoutPreviewViewModelTests.swift`).
- Проверки без ветвлений: один тест — один сценарий, без `if/else` внутри.

## Карта таргетов

| Таргет | Фреймворк | Когда трогать |
|---|---|---|
| `SwiftUI-SotkaAppTests` | Swift Testing | Вся unit-логика iOS: сервисы, ViewModel, модели |
| `SwiftUI-SotkaAppUITests` | XCTest + аргумент `UITest` | Только UI-флоу |
| `SotkaWatch Watch AppTests` | Swift Testing | Только при изменениях watch-таргета |

Моки живут в `SwiftUI-SotkaAppTests/Mocks/`: `MockUserDefaults`, `MockStatusManager`, `MockReviewEventReporter`.

## Routing map

| Задача | Reference |
|---|---|
| Синтаксис `@Test`/`#expect`/`#require`, параметризация, моки, in-memory container — готовые сниппеты | [references/EXAMPLE.md](references/EXAMPLE.md) |
| Как запустить тесты: xcode MCP (workspaceIdentifier), watch, UI-тесты | [references/running-tests.md](references/running-tests.md) |
| «Ручная» проверка UI без автотеста — mobile-mcp | «Ручные» проверки через mobile-mcp ниже |
| Конвенции из правил: TDD, safe unwrapping, офлайн, read-only mode | [references/project-conventions.md](references/project-conventions.md) |

## Common pitfalls → next best move

| Грабли | Next best move |
|---|---|
| Тест с SwiftData без контейнера бьёт по реальному стору | `ModelContainer(for: ..., configurations: ModelConfiguration(isStoredInMemoryOnly: true))` — сниппет в EXAMPLE.md. Исключение — только `SwiftDataMigrationTests.swift` (временный стор на диске, `ModelConfiguration(…, url: storeURL)`); для этого файла линт-правило выключено фильтром пути |
| Flaky async-тест, «иногда падает» | Пометь suite `@MainActor`, жди через `await`, а не `Task.sleep`; гоняй точечно `RunSomeTests` до стабилизации |
| Хардкод имени симулятора в команде | Не хардкодь: xcode MCP выбирает destination сам (для watch-плана — watch-симулятор) |
| Вызов MCP без `workspaceIdentifier` | Всегда передавай `workspace-…` из `XcodeListWorkspaces`; без него вызов падает или уходит в чужой проект |
| Тест упал → сразу перезапуск | `GetConsoleOutput` → прочитай assertion → правь причину. Перезапуск — не отладка |
| Ожидаемая ошибка через do-catch | `#expect(throws: MyError.userNotFound) { try sut.method() }` |
| Запреты (`!`, `UserDefaults.standard`, `#expect(x == true)`, XCTest, мок вне `Mocks/`) | Проверяются линтом (`make check`) |

## «Ручные» проверки через mobile-mcp

Для интерактивной проверки UI **без написанного UI-теста** — mobile-mcp (`opencode.json` проекта): `mobile_list_available_devices` → `mobile_install_app`/`mobile_launch_app` → `mobile_take_screenshot`, `mobile_list_elements_on_screen`, `mobile_swipe_on_screen`, `mobile_get_device_logs`.

- Порядок (проверен end-to-end): установить и запустить билд — xcode MCP `DeviceInteractionStartWorkspaceSession(deviceIdentifier симулятора)` → `DeviceInteractionInstallAndRun` → `DeviceInteractionEndSession`; дальше работать тулами mobile-mcp (`mobile_launch_app` по bundle id `com.oleg991.SwiftUI-SotkaApp`, `mobile_take_screenshot`, `mobile_click_on_screen_at_coordinates` — координаты из скриншота с учётом scale-фактора).
- Сплэш-экран и зависания старта — НЕ через mobile-mcp (клинит RPC-мост): диагностика по скриншотам/логам симулятора.
- Это дополнение, а не замена: регрессионные проверки — только автотесты (unit/UI), mobile-mcp — точечные «ручные» сценарии.

## Verification checklist

- [ ] `import Testing`; у каждого `@Test`/`@Suite` — русское описание
- [ ] Запреты (`!`, `UserDefaults.standard`, `#expect(x == true)`, XCTest в unit-тестах, мок вне `Mocks/`) — проверяется линтом (`make check`); опционалы через `try #require`; `throws`/`async` ровно там, где нужны
- [ ] SwiftData — in-memory container (исключение — `SwiftDataMigrationTests`, п.5 контракта); UserDefaults — изолированный suite
- [ ] Моки взяты из `SwiftUI-SotkaAppTests/Mocks/` или обоснованно добавлены туда
- [ ] Точечный прогон через `RunSomeTests` зелёный; полный прогон — один раз
- [ ] Отчёт — один, по одному прогону (правило `test-execution.md`)
- [ ] Каждый вызов MCP — с явным `workspaceIdentifier`; для watch-таргета — схема `SotkaWatch Watch AppTests`; для UI — аргумент `UITest` учтён
