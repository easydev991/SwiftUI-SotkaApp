# Street Workout Тренировки

<!-- BEGIN_VERSIONS -->
[<img alt="Xcode Version" src="https://img.shields.io/badge/Xcode_Version-27.3-blue">](https://developer.apple.com/xcode/)
[<img alt="Swift Version" src="https://img.shields.io/badge/Swift_Version-6.3.0-orange">](https://swift.org)
[<img alt="iOS Version" src="https://img.shields.io/badge/iOS_Version-17.0-4F9153">](https://www.apple.com/ios/)
<!-- END_VERSIONS -->

> **ℹ️ Сервер `100.workout.su` закрыл все социальные API.** Авторизация через сайт, синхронизация данных и любые другие сетевые запросы недоступны. Приложение работает полностью локально. Доступен только офлайн-вход без аккаунта.

## Реализованный функционал

Описание всех экранов и функций приложения доступно в [карте экранов и функционала](docs/feature-map.md).

## Помощь в разработке

Прежде чем что-то делать, ознакомься с [правилами](.github/CONTRIBUTING.md), пожалуйста.

## Git hooks

- `make setup_hook` подключает git-хуки из версионированной папки `.githooks` (git `core.hooksPath`): `pre-commit`, `pre-push`, `pre-commit-readme-versions`.
- `pre-commit` обновляет бейджи версий в этом README и гейтит застейдженные файлы: `*.swift` — swiftlint (`--strict`), swiftformat и проверка стандартов my-tools; `*.md` — markdownlint. `pre-push` гейтит по диапазону push: `*.swift` — swiftlint, swiftformat и стандарты my-tools; `*.md` — markdownlint; `scripts/`/`Makefile` — тесты скриптов; без my-tools проверка стандартов — предупреждение (детали — в [AGENTS.md](AGENTS.md)).
- Для ручного обновления бейджей: `make update_readme_versions`.

## Скриншоты

Инструкция по генерации и загрузке скриншотов есть в [документации](docs/deployment.md#скриншоты).

### iPhone

| Главный экран | Инфопост | Превью тренировки | Редактор тренировки | Прогресс | Дневник (сетка) | Дневник (список) | Пользовательские упражнения |
| --- | --- | --- | --- | --- | --- | --- | --- |
| <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-1-mainScreen.png"> | <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-2-todayInfopost.png"> | <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-3-workoutPreview.png"> | <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-4-workoutEditor.png"> | <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-5-userProgress.png"> | <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-6-userJournalGrid.png"> | <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-7-userJournalList.png"> | <img src="./fastlane/screenshots/iphone/ru/iPhone 15 Pro Max-8-userExercises.png"> |

### Apple Watch

| Выбор активности | Информация о тренировке | Превью тренировки | Настройка повторов | Редактор тренировки |
| --- | --- | --- | --- | --- |
| <img src="./fastlane/screenshots/watch/ru/Apple Watch Series 8 (45mm)-01_activity_selection.png"> | <img src="./fastlane/screenshots/watch/ru/Apple Watch Series 8 (45mm)-02_training_info.png"> | <img src="./fastlane/screenshots/watch/ru/Apple Watch Series 8 (45mm)-03_workout_preview.png"> | <img src="./fastlane/screenshots/watch/ru/Apple Watch Series 8 (45mm)-04_stepper.png"> | <img src="./fastlane/screenshots/watch/ru/Apple Watch Series 8 (45mm)-05_workout_editor.png"> |

### iPad

| Главный экран | Инфопост | Превью тренировки | Редактор тренировки | Прогресс | Дневник (сетка) | Дневник (список) | Пользовательские упражнения |
| --- | --- | --- | --- | --- | --- | --- | --- |
| <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-1-mainScreen.png"> | <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-2-todayInfopost.png"> | <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-3-workoutPreview.png"> | <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-4-workoutEditor.png"> | <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-5-userProgress.png"> | <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-6-userJournalGrid.png"> | <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-7-userJournalList.png"> | <img src="./fastlane/screenshots/iphone/ru/iPad Pro (12.9-inch) (6th generation)-8-userExercises.png"> |

## Документация

- [Установка и настройка](docs/setup-guide.md) - подробная инструкция по настройке проекта
- [Миграция данных](docs/data-migration.md) - руководство по миграции данных SwiftData
- [Продление календаря](docs/calendar-extension.md) - описание продления после 100-го дня
- [UI-тесты и скриншоты](docs/ui-tests-and-screenshots.md) - запуск `make test_ui`/`make screenshots` и preflight симулятора
- [Публикация приложения](docs/deployment.md) - инструкции по сборке и публикации в AppStore
- Остальная документация есть в папке [docs](docs)
