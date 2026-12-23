# Установка и настройка проекта

## Начало работы

Для подготовки проекта к работе необходимо:

1. Клонировать репозиторий
2. Открыть в терминале папку с проектом
3. Выполнить команду `make setup`

Все команды перечислены в [Makefile](../Makefile), справку можно получить по команде `make help`.

## Форматирование кода

- Используем [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) для форматирования кода
- Правила форматирования перечислены в файле [.swiftformat](../.swiftformat) (сгенерированная sync-копия канона my-tools — руками не править)
- Все правила можно найти [тут](https://github.com/nicklockwood/SwiftFormat/blob/master/Rules.md)
- Для запуска форматирования нужно в папке с проектом выполнить команду:

```shell
make format
```

### Проверки без правок файлов

Команда `make check` запускает только проверки (ничего не правит): `swiftformat --lint`, `swiftlint lint --strict`, `markdownlint --dot "**/*.md"`, `python3 scripts/check_localization.py`, `make test_scripts`, `make check-standards` (стандарты Swift my-tools: структура типов, view-фрагменты, placement) и `make check-ios` (чистая Release-сборка схемы под симулятор + var→let аудит + гейт предупреждений компилятора). Если какого-то инструмента нет, команда выведет подсказку (линтеры — «запусти make setup», my-tools — «установи my-tools (install.sh)») и завершится с ошибкой.

```shell
make check
```

### Как это работает

1. `pre-commit` хук синхронизирует бейджи версий `Xcode/Swift/iOS` в `README.md`, проверяет застейдженные `*.swift` через `swiftlint --strict`, `swiftformat --lint` и `check-swift-standards-for-petprojects --files`, а застейдженные `*.md` — через `markdownlint`
2. `pre-push` хук проверяет форматирование Swift-кода (`swiftformat --lint .`), Markdown-файлы (`markdownlint --dot`), стандарты Swift по всему репо (`check-swift-standards-for-petprojects --repo .`) и запускает тесты скриптов (`make test_scripts`)
3. Отсутствие линтера в хуках — ошибка, а не пропуск проверки; отсутствие my-tools (`check-swift-standards-for-petprojects`) — только предупреждение (публичные клоны остаются коммити́бельными)
4. При нарушении правил форматирования git выдаст ошибку и подскажет команду для запуска `SwiftFormat`
5. Запускаем команду в терминале и выполняется форматирование кода

### Как обновить SwiftFormat

Выполняем команду в терминале в папке с проектом:

```shell
make update_swiftformat
```

или сразу:

```shell
make update
```

Команда `make update` также автоматически обновляет версии в `README.md`.

Если нужно обновить только бейджи версий в README:

```shell
make update_readme_versions
```

Если нужно запустить только unit-тесты утилиты обновления README:

```shell
make test_readme_versions
```

## Шпаргалка

### Настройка базовых параметров приложения  

`Xcode -> SwiftUI-SotkaApp -> Target: SwiftUI-SotkaApp -> General`

- `Display Name` - название приложения на экране смартфона
- `Version` - версия приложения для магазина
- `Build` - версия сборки для `TestFlight`
