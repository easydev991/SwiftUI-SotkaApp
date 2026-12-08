# Установка и настройка проекта

## Начало работы

Для подготовки проекта к работе необходимо:

1. Клонировать репозиторий
2. Открыть в терминале папку с проектом
3. Выполнить команду `make setup`

Все команды перечислены в [Makefile](../Makefile), справку можно получить по команде `make help`.

## Форматирование кода

- Используем [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) для форматирования кода
- Правила форматирования перечислены в файле [.swiftformat](../.swiftformat)
- Все правила можно найти [тут](https://github.com/nicklockwood/SwiftFormat/blob/master/Rules.md)
- Для запуска форматирования нужно в папке с проектом выполнить команду:

```shell
make format
```

### Проверки без правок файлов

Команда `make check` запускает только проверки (ничего не правит): `swiftformat --lint`, `swiftlint lint --strict`, `markdownlint --dot "**/*.md"`, `python3 scripts/check_localization.py` и `make test_scripts`. Если какого-то инструмента нет, команда выведет напоминание запустить `make setup` и завершится с ошибкой.

```shell
make check
```

### Как это работает

1. `pre-commit` хук синхронизирует бейджи версий `Xcode/Swift/iOS` в `README.md`, проверяет застейдженные `*.swift` через `swiftlint --strict` и `swiftformat --lint`, а застейдженные `*.md` — через `markdownlint`
2. `pre-push` хук проверяет форматирование Swift-кода (`swiftformat --lint .`), строгий линт всего репозитория (`swiftlint lint --strict`), Markdown-файлы (`markdownlint --dot`) и запускает тесты скриптов (`make test_scripts`)
3. Отсутствие любого из инструментов в хуках — ошибка, а не пропуск проверки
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
