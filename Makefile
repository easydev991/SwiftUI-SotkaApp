.PHONY: help setup setup_hook setup_snapshot setup_fastlane setup_ssh setup_markdownlint setup_periphery update update_fastlane update_swiftformat update_readme_versions test_readme_versions test_scripts test_ui_preflight_script test_get_video_titles_script test_new_test_script test_check_localization_script test_zcode_tool_guard_script get_video_titles check_localization check check-standards check-ios format screenshots ui_preflight_test_ui ui_preflight_screenshots upload_screenshots testflight fastlane increment_build test_ui scan_unused_code

# Цвета и шрифт
YELLOW=\033[1;33m
GREEN=\033[1;32m
RED=\033[1;31m
BOLD=\033[1m
RESET=\033[0m

# Версия Ruby в проекте (читается из .ruby-version)
RUBY_VERSION := $(shell cat .ruby-version)

# Версия Swift в проекте
SWIFT_VERSION=6.3.0

# Глобальные настройки шелла
SHELL := /bin/bash
.ONESHELL:
BUNDLE_EXEC := RBENV_VERSION=$(RUBY_VERSION) bundle exec
UI_PREFLIGHT_SCRIPT := ./scripts/simulator_ui_preflight.sh
IOS_SIM_DEST ?= platform=iOS Simulator,name=iPhone 17
TEST_DERIVED_DATA_PATH ?= /tmp/SwiftUI-SotkaApp-test-derived-data
APP_BUNDLE_ID ?= com.oleg991.SwiftUI-SotkaApp
UI_PREFLIGHT_PERMISSIONS ?= photos,microphone,media-library,motion
SNAPSHOT_IOS_DEVICE_1 ?= iPhone 15 Pro Max
SNAPSHOT_IOS_DEVICE_2 ?= iPad Pro (12.9-inch) (6th generation)

## help: Показать это справочное сообщение
help:
	@echo "Доступные команды Makefile:"
	@sed -n 's/^##//p' ${MAKEFILE_LIST} | \
	awk -F ':' -v bold="$(BOLD)" -v reset="$(RESET)" '{ lines[NR] = $$0; if ($$0 ~ /^ [A-Za-z_]/ && length($$1) - 1 > w) w = length($$1) - 1 } \
	END { for (i = 1; i <= NR; i++) { line = lines[i]; \
	if (line !~ /^ [A-Za-z_]/) { printf "  %s  %s\n", sprintf("%-" w "s", ""), line; continue } \
	nf = split(line, f, ":"); name = f[1]; sub(/^ /, "", name); \
	if (nf == 1) { printf "  %s%s%s\n", bold, name, reset; continue } \
	desc = f[2]; for (j = 3; j <= nf; j++) desc = desc ":" f[j]; \
	printf "  %s%s%s  %s\n", bold, sprintf("%-" w "s", name), reset, desc } }'
	@echo "\nРекомендуется сначала выполнить команду '$(BOLD)make setup$(RESET)'"
	
## setup: Проверить и установить все необходимые инструменты и зависимости для проекта (Homebrew, rbenv, Ruby, Bundler, fastlane, swiftformat)
setup:
	@bash -c '\
	set -e; \
	printf "$(YELLOW)Проверка наличия Homebrew...$(RESET)\n"; \
	if ! command -v brew >/dev/null 2>&1; then \
		printf "$(YELLOW)Homebrew не установлен. Устанавливаю...$(RESET)\n"; \
		/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; \
	fi; \
	printf "$(GREEN)Homebrew установлен$(RESET)\n"; \
	\
	printf "$(YELLOW)Проверка наличия rbenv...$(RESET)\n"; \
	if ! command -v rbenv >/dev/null 2>&1; then \
		printf "$(YELLOW)rbenv не установлен. Устанавливаю...$(RESET)\n"; \
		brew install rbenv ruby-build; \
	fi; \
	printf "$(GREEN)rbenv установлен$(RESET)\n"; \
	\
	printf "$(YELLOW)Проверка наличия Ruby версии $(RUBY_VERSION)...$(RESET)\n"; \
	if ! rbenv versions | grep -q $(RUBY_VERSION); then \
		printf "$(YELLOW)Ruby $(RUBY_VERSION) не установлен. Устанавливаю...$(RESET)\n"; \
		rbenv install $(RUBY_VERSION); \
	fi; \
	printf "$(GREEN)Ruby $$(rbenv versions | grep $(RUBY_VERSION))$(RESET)\n"; \
	\
	printf "$(YELLOW)Проверка содержимого файла .ruby-version...$(RESET)\n"; \
	if [ ! -f .ruby-version ] || [ "$$(cat .ruby-version)" != "$(RUBY_VERSION)" ]; then \
		printf "$(YELLOW)Файл .ruby-version не найден или содержит неверную версию. Обновляю...$(RESET)\n"; \
		echo "$(RUBY_VERSION)" > .ruby-version; \
	else \
		printf "$(GREEN)Файл .ruby-version корректно настроен$(RESET)\n"; \
	fi; \
	\
	eval "$$(rbenv init -)"; \
	rbenv local $(RUBY_VERSION); \
	printf "$(GREEN)Ruby активирован локально для проекта$(RESET)\n"; \
	\
	printf "$(YELLOW)Проверка наличия Bundler нужной версии...$(RESET)\n"; \
	BUNDLER_VERSION=""; \
	if [ -f Gemfile.lock ]; then \
		BUNDLER_VERSION=$$(grep -A 1 "BUNDLED WITH" Gemfile.lock | tail -n 1 | xargs); \
		if [ -z "$$BUNDLER_VERSION" ]; then \
			printf "$(RED)Не удалось определить версию Bundler из Gemfile.lock$(RESET)\n"; \
			exit 1; \
		fi; \
		if ! gem list -i bundler -v "$$BUNDLER_VERSION" >/dev/null 2>&1; then \
			printf "$(YELLOW)Bundler версии $$BUNDLER_VERSION не установлен. Устанавливаю...$(RESET)\n"; \
			gem install bundler -v "$$BUNDLER_VERSION"; \
			if [ $$? -ne 0 ]; then \
				printf "$(RED)Ошибка установки Bundler версии $$BUNDLER_VERSION$(RESET)\n"; \
				exit 1; \
			fi; \
		else \
			printf "$(GREEN)Bundler версии $$BUNDLER_VERSION уже установлен$(RESET)\n"; \
		fi; \
	else \
		printf "$(YELLOW)Файл Gemfile.lock не найден, устанавливаю последнюю версию bundler...$(RESET)\n"; \
		gem install bundler; \
	fi; \
	\
	printf "$(YELLOW)Проверка наличия Gemfile...$(RESET)\n"; \
	if [ ! -f Gemfile ]; then \
		printf "$(YELLOW)Gemfile не найден. Создаю новый Gemfile...$(RESET)\n"; \
		bundle init; \
		printf "gem '\''fastlane'\''\n" >> Gemfile; \
		printf "$(GREEN)Gemfile создан и fastlane добавлен в зависимости$(RESET)\n"; \
	else \
		printf "$(GREEN)Gemfile уже существует$(RESET)\n"; \
	fi; \
	\
	printf "$(YELLOW)Проверка Ruby-зависимостей из Gemfile...$(RESET)\n"; \
	if [ -f Gemfile ]; then \
		if ! bundle check >/dev/null 2>&1; then \
			printf "$(YELLOW)Зависимости не установлены. Выполняется bundle install...$(RESET)\n"; \
			bundle install; \
			if [ $$? -ne 0 ]; then \
				printf "$(RED)Невозможно продолжить без всех Ruby-зависимостей$(RESET)\n"; \
				exit 1; \
			fi; \
			printf "$(GREEN)Все Ruby-зависимости успешно установлены$(RESET)\n"; \
		else \
			printf "$(GREEN)Все Ruby-зависимости уже установлены$(RESET)\n"; \
		fi; \
	else \
		printf "$(YELLOW)Файл Gemfile не найден, пропуск установки Ruby-зависимостей$(RESET)\n"; \
	fi; \
	\
	printf "$(YELLOW)Проверка наличия swiftformat...$(RESET)\n"; \
	if ! command -v swiftformat >/dev/null 2>&1; then \
		printf "$(YELLOW)swiftformat не установлен. Устанавливаю...$(RESET)\n"; \
		brew install swiftformat; \
		printf "$(GREEN)swiftformat успешно установлен$(RESET)\n"; \
	else \
		printf "$(GREEN)swiftformat уже установлен$(RESET)\n"; \
	fi; \
	\
	printf "$(YELLOW)Проверка наличия swiftlint...$(RESET)\n"; \
	if ! command -v swiftlint >/dev/null 2>&1; then \
		printf "$(YELLOW)swiftlint не установлен. Устанавливаю...$(RESET)\n"; \
		brew install swiftlint; \
		printf "$(GREEN)swiftlint успешно установлен$(RESET)\n"; \
	else \
		printf "$(GREEN)swiftlint уже установлен$(RESET)\n"; \
	fi; \
	'
	
	@$(MAKE) setup_hook
	@$(MAKE) setup_fastlane
	@$(MAKE) setup_snapshot
	@$(MAKE) setup_ssh
	@$(MAKE) setup_markdownlint
	@$(MAKE) setup_periphery
	
## setup_hook: Подключить git-хуки из версионированной папки .githooks (git core.hooksPath)
setup_hook:
	@git config core.hooksPath .githooks
	@printf "$(GREEN)git hooksPath -> .githooks: pre-commit, pre-push и pre-commit-readme-versions берутся прямо из репо, копии в .git/hooks не нужны$(RESET)\n"

## setup_snapshot: Проверить инициализацию fastlane/fastlane snapshot, при необходимости предложить варианты установки
setup_snapshot:
	@printf "$(YELLOW)Проверка установки fastlane...$(RESET)\n"
	@if [ -d fastlane ] && [ -f fastlane/Fastfile ]; then \
		printf "$(GREEN)fastlane уже инициализирован в проекте$(RESET)\n"; \
		if [ ! -f fastlane/Snapfile ]; then \
			printf "$(YELLOW)Snapfile не найден, выполняется инициализация fastlane snapshot...$(RESET)\n"; \
			bundle exec fastlane snapshot init; \
			printf "$(GREEN)fastlane snapshot успешно инициализирован$(RESET)\n"; \
		else \
			printf "$(GREEN)fastlane snapshot уже готов к использованию$(RESET)\n"; \
		fi \
	else \
		printf "$(YELLOW)fastlane не инициализирован в проекте$(RESET)\n"; \
		printf "Выберите действие:\n"; \
		printf "  1 — Установить только fastlane snapshot (Snapfile, без Fastfile)\n"; \
		printf "  2 — Не устанавливать fastlane (вы сможете сделать это вручную)\n"; \
		read -p "Ваш выбор (1/2): " choice; \
		if [ "$$choice" = "1" ]; then \
			if [ ! -f fastlane/Snapfile ]; then \
				mkdir -p fastlane; \
				bundle exec fastlane snapshot init; \
				printf "$(GREEN)fastlane snapshot успешно инициализирован$(RESET)\n"; \
			else \
				printf "$(GREEN)fastlane snapshot уже готов к использованию$(RESET)\n"; \
			fi \
		else \
			printf "$(YELLOW)Вы можете установить fastlane вручную командой:$(RESET)\n"; \
			printf "  make setup_fastlane\n"; \
			printf "$(YELLOW)После этого можно запустить генерацию скриншотов командой 'make screenshots'$(RESET)\n"; \
		fi \
	fi
	
## setup_fastlane: Инициализировать fastlane в проекте (пошаговый процесс)
setup_fastlane:
	@bash -c '\
	set -e; \
	if ! command -v bundler >/dev/null 2>&1 && ! command -v bundle >/dev/null 2>&1; then \
		printf "$(YELLOW)Не найден bundler. Запустите команду: make setup$(RESET)\n"; \
		exit 1; \
	fi; \
	if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
		printf "$(YELLOW)Инициализация fastlane...$(RESET)\n"; \
		eval "$$(rbenv init -)"; \
		rbenv shell $(RUBY_VERSION); \
		bundle exec fastlane init; \
	else \
		printf "$(GREEN)fastlane уже инициализирован$(RESET)\n"; \
	fi; \
	'

## setup_markdownlint: Проверить и установить Node.js и markdownlint-cli для форматирования Markdown-файлов
setup_markdownlint:
	@printf "$(YELLOW)Проверка наличия Node.js/npm...$(RESET)\\n"
	@if ! command -v npm >/dev/null 2>&1; then \
		printf "$(YELLOW)Node.js/npm не установлен. Устанавливаю через Homebrew...$(RESET)\\n"; \
		brew install node; \
		printf "$(GREEN)Node.js/npm успешно установлен$(RESET)\\n"; \
	else \
		printf "$(GREEN)Node.js/npm уже установлен$(RESET)\\n"; \
	fi
	@printf "$(YELLOW)Проверка наличия markdownlint-cli...$(RESET)\\n"
	@if ! command -v markdownlint >/dev/null 2>&1; then \
		printf "$(YELLOW)markdownlint-cli не установлен. Устанавливаю...$(RESET)\\n"; \
		npm install -g markdownlint-cli; \
		printf "$(GREEN)markdownlint-cli успешно установлен$(RESET)\\n"; \
	else \
		printf "$(GREEN)markdownlint-cli уже установлен$(RESET)\\n"; \
	fi

## setup_periphery: Установить Periphery через Mint для поиска неиспользуемого кода
setup_periphery:
	@printf "$(YELLOW)Проверка наличия Mint...$(RESET)\\n"
	@if ! command -v mint >/dev/null 2>&1; then \
		printf "$(YELLOW)Mint не установлен. Устанавливаю через Homebrew...$(RESET)\\n"; \
		brew install mint; \
		printf "$(GREEN)Mint установлен$(RESET)\\n"; \
	fi
	@printf "$(YELLOW)Установка Periphery через Mint...$(RESET)\\n"
	@mint install peripheryapp/periphery
	@printf "$(GREEN)Periphery установлен$(RESET)\\n"

## update: Обновить fastlane и его зависимости
update: update_fastlane

## update_readme_versions: Обновить бейджи версий Xcode/Swift/iOS в README.md
update_readme_versions:
	@printf "$(YELLOW)Обновляю версии Xcode/Swift/iOS в README.md...$(RESET)\n"
	@python3 scripts/update_readme_versions.py --root .
	@printf "$(GREEN)Версии в README.md обновлены$(RESET)\n"

## test_readme_versions: Запустить unit-тесты утилиты обновления README
test_readme_versions:
	@python3 -m unittest scripts.tests.test_update_readme_versions

## test_ui_preflight_script: Запустить unit-тесты скрипта simulator_ui_preflight.sh
test_ui_preflight_script:
	@python3 -m unittest scripts.tests.test_simulator_ui_preflight

## test_get_video_titles_script: Запустить unit-тесты скрипта get_video_titles.py
test_get_video_titles_script:
	@python3 -m unittest scripts.tests.test_get_video_titles

## test_new_test_script: Запустить unit-тесты скрипта new_test.py
test_new_test_script:
	@python3 -m unittest scripts.tests.test_new_test

## test_check_localization_script: Запустить unit-тесты скрипта check_localization.py
test_check_localization_script:
	@python3 -m unittest scripts.tests.test_check_localization

## test_zcode_tool_guard_script: Запустить unit-тесты скрипта zcode_tool_guard.py
test_zcode_tool_guard_script:
	@python3 -m unittest scripts.tests.test_zcode_tool_guard

## check_localization: Проверить, что у переводимых ключей Localizable.xcstrings есть переводы ru и en
check_localization:
	@python3 scripts/check_localization.py --root .

## get_video_titles: Обновить локальный JSON с заголовками YouTube-видео
get_video_titles:
	@if [ -z "$$YOUTUBE_API_KEY" ]; then \
		printf "$(RED)Переменная YOUTUBE_API_KEY не установлена$(RESET)\n"; \
		printf "$(YELLOW)Подсказка: set -a; source .env.youtube.local; set +a$(RESET)\n"; \
		exit 1; \
	fi
	@python3 scripts/get_video_titles.py

## test_scripts: Запустить все тесты python-скриптов (быстро, <1 c)
test_scripts:
	@$(MAKE) test_readme_versions
	@$(MAKE) test_ui_preflight_script
	@$(MAKE) test_get_video_titles_script
	@$(MAKE) test_new_test_script
	@$(MAKE) test_check_localization_script
	@$(MAKE) test_zcode_tool_guard_script

# bundle outdated выходит с кодом 1 и при наличии обновлений, и при ошибке, а старый
# bundler пишет текст ошибки в stdout — обновление подтверждает только строка
# parseable "fastlane (newest ...)". stderr не прячем: там прогресс и текст ошибки.
## update_fastlane: Обновить только fastlane и его зависимости
update_fastlane:
	@printf "$(YELLOW)Проверка обновлений fastlane (bundle outdated, до пары минут)...$(RESET)\n"; \
	txt="$$( $(BUNDLE_EXEC) bundle outdated fastlane --parseable)"; status=$$?; \
	txt="$$(printf '%s\n' "$$txt" | grep .)"; \
	if printf '%s\n' "$$txt" | grep -q '^fastlane (newest '; then \
		printf "$(YELLOW)Есть обновления: %s$(RESET)\n" "$$txt"; \
		printf "$(YELLOW)Обновление fastlane (bundle update)...$(RESET)\n"; \
		$(BUNDLE_EXEC) bundle update fastlane || exit $$?; \
		printf "$(GREEN)fastlane обновлён до версии %s вместе с зависимостями. Не забудьте закоммитить новый Gemfile.lock!$(RESET)\n" "$$(grep '^ *fastlane (' Gemfile.lock | head -1 | awk -F'[()]' '{print $$2}')"; \
	elif [ "$$status" -ne 0 ]; then \
		printf "$(RED)bundle outdated завершился с ошибкой (exit $$status)%s$(RESET)\n" "$${txt:+: $$txt}"; \
		exit 1; \
	else \
		printf "$(GREEN)Обновлений нет, fastlane %s$(RESET)\n" "$$(grep '^ *fastlane (' Gemfile.lock | head -1 | awk -F'[()]' '{print $$2}')"; \
	fi

## update_swiftformat: Обновить только swiftformat через Homebrew
update_swiftformat:
	@printf "$(YELLOW)Проверка наличия обновлений swiftformat...$(RESET)\n"
	@INSTALLED_VER=$$(brew list --versions swiftformat | awk '{print $$2}'); \
	LATEST_VER=$$(brew info swiftformat --json=v1 | grep -m 1 '"versions"' -A 4 | grep '"stable"' | awk -F'"' '{print $$4}'); \
	if [ "$$INSTALLED_VER" != "$$LATEST_VER" ]; then \
		printf "$(YELLOW)Доступна новая версия swiftformat ($$INSTALLED_VER -> $$LATEST_VER), обновление...$(RESET)\n"; \
		brew upgrade swiftformat; \
		printf "$(GREEN)swiftformat обновлён до версии $$LATEST_VER$(RESET)\n"; \
	else \
		printf "$(GREEN)swiftformat уже самой свежей версии ($$INSTALLED_VER)$(RESET)\n"; \
	fi

## check: Запустить только проверки (ничего не правит): swiftformat --lint, swiftlint --strict, markdownlint, check_localization, тесты скриптов, стандарты my-tools, чистая Release-сборка + var→let и предупреждения компилятора
check:
	@if ! command -v swiftformat >/dev/null 2>&1 || ! command -v swiftlint >/dev/null 2>&1 || ! command -v markdownlint >/dev/null 2>&1; then \
		printf "$(RED)Отсутствуют инструменты (swiftformat/swiftlint/markdownlint). Запусти make setup$(RESET)\n"; \
		exit 1; \
	fi
	@printf "$(YELLOW)swiftformat --lint...$(RESET)\n"
	@swiftformat --lint .
	@printf "$(YELLOW)swiftlint lint --strict...$(RESET)\n"
	@swiftlint lint --strict --quiet
	@printf "$(YELLOW)markdownlint...$(RESET)\n"
	@markdownlint --dot "**/*.md"
	@printf "$(YELLOW)check_localization...$(RESET)\n"
	@$(MAKE) check_localization
	@printf "$(YELLOW)make test_scripts...$(RESET)\n"
	@$(MAKE) test_scripts
	@printf "$(YELLOW)make check-standards...$(RESET)\n"
	@$(MAKE) check-standards
	@printf "$(YELLOW)make check-ios...$(RESET)\n"
	@$(MAKE) check-ios
	@printf "$(GREEN)Все проверки пройдены$(RESET)\n"

# Имена с дефисом — сознательное отклонение от подчёрк-стиля остальных целей:
# зеркало имён команд my-tools (единая конвенция планов инициативы).
## check-standards: Проверка стандартов Swift my-tools (check-swift-standards-for-petprojects --repo): один тип на файл, view-фрагменты, размещение
check-standards:
	@if ! command -v check-swift-standards-for-petprojects >/dev/null 2>&1; then \
		printf "$(RED)check-swift-standards-for-petprojects не найден. Установи my-tools (install.sh)$(RESET)\n"; \
		exit 1; \
	fi
	@printf "$(YELLOW)Стандарты Swift (check-swift-standards-for-petprojects --repo .)...$(RESET)\n"
	@check-swift-standards-for-petprojects --repo .

## check-ios: Чистая Release-сборка схемы SwiftUI-SotkaApp под iOS-симулятор (shell-xcodebuild, лог во временный каталог вне репо) + var→let и предупреждения компилятора по логу (my-tools)
# Release — паритет с TestFlight; clean — полный лог: инкрементальная сборка
# печатает диагностики только перекомпилированных файлов.
check-ios:
	@if ! command -v check-var-let-for-petprojects >/dev/null 2>&1 || ! command -v check-compiler-warnings-for-petprojects >/dev/null 2>&1; then \
		printf "$(RED)check-var-let-for-petprojects / check-compiler-warnings-for-petprojects не найдены. Установи my-tools (install.sh)$(RESET)\n"; \
		exit 1; \
	fi
	@printf "$(YELLOW)Чистая Release-сборка SwiftUI-SotkaApp (xcodebuild, $(IOS_SIM_DEST)) — может занять несколько минут...$(RESET)\n"; \
	log_dir=$$(mktemp -d); log=$$log_dir/check-ios-build.log; \
	if ! xcodebuild -project SwiftUI-SotkaApp.xcodeproj -scheme SwiftUI-SotkaApp -configuration Release -destination '$(IOS_SIM_DEST)' clean build >"$$log" 2>&1; then \
		printf "$(RED)Сборка не удалась. Последние строки лога:$(RESET)\n"; \
		tail -n 40 "$$log"; \
		rm -f "$$log"; rmdir "$$log_dir"; \
		exit 1; \
	fi; \
	printf "$(GREEN)Сборка в порядке$(RESET)\n"; \
	printf "$(YELLOW)var→let по логу сборки (check-var-let-for-petprojects)...$(RESET)\n"; \
	if ! check-var-let-for-petprojects "$$log"; then \
		rm -f "$$log"; rmdir "$$log_dir"; \
		exit 1; \
	fi; \
	printf "$(YELLOW)Предупреждения компилятора по логу сборки (check-compiler-warnings-for-petprojects)...$(RESET)\n"; \
	if ! check-compiler-warnings-for-petprojects "$$log"; then \
		rm -f "$$log"; rmdir "$$log_dir"; \
		exit 1; \
	fi; \
	rm -f "$$log"; rmdir "$$log_dir"; \
	printf "$(GREEN)check-ios пройден$(RESET)\n"

## format: Запустить автоматическое форматирование Swift-кода с помощью swiftformat
format:
	@if ! command -v brew >/dev/null 2>&1 || ! command -v swiftformat >/dev/null 2>&1; then \
		$(MAKE) setup; \
	fi; \
	if ! command -v brew >/dev/null 2>&1 || ! command -v swiftformat >/dev/null 2>&1; then \
		printf "$(RED)Невозможно выполнить команду без нужных зависимостей$(RESET)\n"; \
		exit 1; \
	fi
	@if [ ! -f .swift-version ]; then \
		printf "$(YELLOW)Файл .swift-version не найден. Создаю файл с версией Swift $(SWIFT_VERSION)...$(RESET)\n"; \
		echo "$(SWIFT_VERSION)" > .swift-version; \
		printf "$(GREEN)Файл .swift-version создан с версией $(SWIFT_VERSION)$(RESET)\n"; \
	else \
		printf "$(GREEN)Файл .swift-version уже существует$(RESET)\n"; \
	fi
	@printf "$(YELLOW)Запуск swiftformat...$(RESET)\n"
	@swiftformat .
	@printf "$(GREEN)Форматирование Swift-кода завершено!$(RESET)\n"
	@if command -v markdownlint >/dev/null 2>&1; then \
		printf "$(YELLOW)Форматирование Markdown-файлов...$(RESET)\\n"; \
		markdownlint --fix --dot "**/*.md" && printf "$(GREEN_NORMAL)Markdown-файлы успешно отформатированы$(RESET)\\n"; \
	else \
		echo "$(YELLOW)markdownlint-cli не установлен. Для установки: npm install -g markdownlint-cli$(RESET)"; \
	fi

## screenshots: Запустить fastlane snapshot для генерации скриншотов приложения
screenshots:
	@bash -c '\
	set -e; \
	if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
		printf "$(YELLOW)fastlane не инициализирован в проекте$(RESET)\n"; \
		$(MAKE) setup_snapshot; \
		if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
			printf "$(RED)Нужно инициализировать fastlane перед использованием$(RESET)\n"; \
			exit 1; \
		fi; \
	fi; \
	$(MAKE) ui_preflight_screenshots; \
	printf "$(YELLOW)Запуск fastlane snapshot...$(RESET)\n"; \
	$(BUNDLE_EXEC) fastlane screenshots; \
	'

## ui_preflight_test_ui: Преднастройка iOS-симулятора для стабильного запуска UI-тестов
ui_preflight_test_ui:
	@$(UI_PREFLIGHT_SCRIPT) \
		--destination '$(IOS_SIM_DEST)' \
		--bundle-id '$(APP_BUNDLE_ID)' \
		--permissions '$(UI_PREFLIGHT_PERMISSIONS)'

## ui_preflight_screenshots: Преднастройка iOS-симуляторов для fastlane screenshots
ui_preflight_screenshots:
	@$(UI_PREFLIGHT_SCRIPT) \
		--device '$(SNAPSHOT_IOS_DEVICE_1)' \
		--bundle-id '$(APP_BUNDLE_ID)' \
		--permissions '$(UI_PREFLIGHT_PERMISSIONS)'
	@$(UI_PREFLIGHT_SCRIPT) \
		--device '$(SNAPSHOT_IOS_DEVICE_2)' \
		--bundle-id '$(APP_BUNDLE_ID)' \
		--permissions '$(UI_PREFLIGHT_PERMISSIONS)'

## watch_screenshots: Запустить fastlane snapshot для генерации скриншотов Apple Watch
watch_screenshots:
	@bash -c '\
	set -e; \
	if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
		printf "$(YELLOW)fastlane не инициализирован в проекте$(RESET)\n"; \
		exit 1; \
	fi; \
	printf "$(YELLOW)Запуск fastlane watch_screenshots...$(RESET)\n"; \
	$(BUNDLE_EXEC) fastlane watch_screenshots; \
	'

## scan_unused_code: Запустить поиск неиспользуемого кода через Periphery (предварительно собери проект: xcode MCP BuildProject)
scan_unused_code:
	@PERIPHERY=$$(command -v periphery 2>/dev/null || echo "$$HOME/.mint/bin/periphery"); \
	if [ ! -x "$$PERIPHERY" ]; then \
		printf "$(RED)periphery не найден. Установи: make setup_periphery$(RESET)\n"; \
		exit 1; \
	fi; \
	printf "$(YELLOW)Поиск неиспользуемого кода через Periphery...$(RESET)\n"; \
	BUILD_DIR=$$(xcodebuild -project SwiftUI-SotkaApp.xcodeproj -scheme SwiftUI-SotkaApp -showBuildSettings 2>/dev/null | grep -m1 "^    BUILD_DIR = " | sed 's/^    BUILD_DIR = //'); \
	if [ -z "$$BUILD_DIR" ]; then \
		printf "$(RED)Не удалось определить BUILD_DIR. Собери проект: xcode MCP BuildProject$(RESET)\n"; \
		exit 1; \
	fi; \
	INDEX_STORE="$$(dirname "$$(dirname "$$BUILD_DIR")")/Index.noindex/DataStore"; \
	if [ ! -d "$$INDEX_STORE" ]; then \
		printf "$(YELLOW)IndexStore не найден: $$INDEX_STORE$(RESET)\n"; \
		printf "$(YELLOW)Собери проект: xcode MCP BuildProject$(RESET)\n"; \
		exit 1; \
	fi; \
	"$$PERIPHERY" scan --config .periphery.yml --skip-build --index-store-path "$$INDEX_STORE"

## test_ui: Запускает UI-тесты iOS-приложения в терминале
test_ui:
	$(MAKE) ui_preflight_test_ui
	xcodebuild -project SwiftUI-SotkaApp.xcodeproj \
		-scheme SwiftUI-SotkaAppUITests \
		-resolvePackageDependencies
	xcodebuild -project SwiftUI-SotkaApp.xcodeproj \
		-scheme SwiftUI-SotkaAppUITests \
		-sdk iphonesimulator \
		-destination '$(IOS_SIM_DEST)' \
		-derivedDataPath '$(TEST_DERIVED_DATA_PATH)' \
		build-for-testing -testPlan SwiftUI-SotkaAppUITests
	@WATCH_INFO_PLIST="$(TEST_DERIVED_DATA_PATH)/Build/Products/Debug-iphonesimulator/SwiftUI-SotkaApp.app/Watch/SotkaWatch Watch App.app/Info.plist"; \
	if [ -f "$$WATCH_INFO_PLIST" ]; then \
		/usr/libexec/PlistBuddy -c "Delete :UIDeviceFamily" "$$WATCH_INFO_PLIST" >/dev/null 2>&1 || true; \
		/usr/libexec/PlistBuddy -c "Add :UIDeviceFamily array" "$$WATCH_INFO_PLIST"; \
		/usr/libexec/PlistBuddy -c "Add :UIDeviceFamily:0 integer 4" "$$WATCH_INFO_PLIST"; \
		/usr/libexec/PlistBuddy -c "Set :WKApplication true" "$$WATCH_INFO_PLIST" >/dev/null 2>&1 || \
		/usr/libexec/PlistBuddy -c "Add :WKApplication bool true" "$$WATCH_INFO_PLIST"; \
	fi
	xcodebuild -project SwiftUI-SotkaApp.xcodeproj \
		-scheme SwiftUI-SotkaAppUITests \
		-sdk iphonesimulator \
		-destination '$(IOS_SIM_DEST)' \
		-derivedDataPath '$(TEST_DERIVED_DATA_PATH)' \
		test-without-building -testPlan SwiftUI-SotkaAppUITests \
		-test-timeouts-enabled NO

## setup_ssh: Настраивает SSH-доступ к GitHub (интерактивно: создаст ключ при необходимости, добавит в агент, опционально добавит ключ в аккаунт GitHub)
setup_ssh:
	@printf "$(YELLOW)Проверка SSH-доступа к GitHub...$(RESET)\n"
	@if ssh -T git@github.com 2>&1 | grep -q "successfully authenticated"; then \
		printf "$(GREEN)SSH-доступ к GitHub уже настроен$(RESET)\n"; \
		exit 0; \
	fi
	@# Проверка наличия jq
	@if ! command -v jq >/dev/null 2>&1; then \
		printf "$(YELLOW)Утилита jq не найдена. Устанавливаю через Homebrew...$(RESET)\n"; \
		if command -v brew >/dev/null 2>&1; then brew install jq; else printf "$(RED)Homebrew не найден. Установите jq вручную и повторите.$(RESET)\n"; exit 1; fi; \
	fi
	@# Создание каталога ~/.ssh при необходимости
	@if [ ! -d $$HOME/.ssh ]; then \
		mkdir -p $$HOME/.ssh; \
		printf "$(GREEN)Создана папка ~/.ssh$(RESET)\n"; \
	fi
	@# Создание ключа, если отсутствует (email запрашивается явно)
	@if [ ! -f $$HOME/.ssh/id_ed25519 ]; then \
		read -p "Введите email для комментария ключа: " KEY_EMAIL; \
		while [ -z "$$KEY_EMAIL" ]; do read -p "Email не может быть пустым. Введите email: " KEY_EMAIL; done; \
		printf "$(YELLOW)Создаю новый SSH-ключ id_ed25519...$(RESET)\n"; \
		ssh-keygen -t ed25519 -N "" -C "$$KEY_EMAIL" -f $$HOME/.ssh/id_ed25519; \
	else \
		printf "$(GREEN)SSH-ключ $$HOME/.ssh/id_ed25519 уже существует$(RESET)\n"; \
	fi
	@# Запуск ssh-agent и добавление ключа
	@eval "$$((ssh-agent -s) 2>/dev/null)" >/dev/null || true
	@ssh-add -K $$HOME/.ssh/id_ed25519 >/dev/null 2>&1 || ssh-add $$HOME/.ssh/id_ed25519 >/dev/null 2>&1 || true
	@# Настройка ~/.ssh/config для github.com
	@CONFIG_FILE="$$HOME/.ssh/config"; \
	HOST_ENTRY="Host github.com\n  HostName github.com\n  User git\n  AddKeysToAgent yes\n  UseKeychain yes\n  IdentityFile $$HOME/.ssh/id_ed25519\n"; \
	if [ -f "$$CONFIG_FILE" ]; then \
		if ! grep -q "Host github.com" "$$CONFIG_FILE"; then \
			echo "$$HOST_ENTRY" >> "$$CONFIG_FILE"; \
			printf "$(GREEN)Добавлена секция для github.com в ~/.ssh/config$(RESET)\n"; \
		else \
			printf "$(GREEN)Секция для github.com уже есть в ~/.ssh/config$(RESET)\n"; \
		fi; \
	else \
		echo "$$HOST_ENTRY" > "$$CONFIG_FILE"; \
		chmod 600 "$$CONFIG_FILE"; \
		printf "$(GREEN)Создан ~/.ssh/config с секцией для github.com$(RESET)\n"; \
	fi
	@# Предложение добавить публичный ключ в аккаунт GitHub через API
	@printf "$(YELLOW)Добавление публичного ключа в ваш аккаунт GitHub через API...$(RESET)\n"; \
	printf "Требуется персональный токен GitHub с правом 'admin:public_key'.\n"; \
	read -p "Добавить ключ в GitHub через API? [y/N]: " ADD_GH; \
	if [[ "$$ADD_GH" =~ ^[Yy]$$ ]]; then \
		read -p "Введите ваш GitHub Personal Access Token: " TOKEN; \
		read -p "Введите название для SSH-ключа (например, 'work-macbook'): " TITLE; \
		if [ -z "$$TITLE" ]; then TITLE="SwiftUI-SotkaApp key"; fi; \
		PUB_KEY=$$(cat $$HOME/.ssh/id_ed25519.pub); \
		DATA=$$(jq -n --arg title "$$TITLE" --arg key "$$PUB_KEY" '{title:$$title, key:$$key}'); \
		RESPONSE=$$(curl -s -w "\n%{http_code}" -X POST "https://api.github.com/user/keys" -H "Accept: application/vnd.github+json" -H "Authorization: token $$TOKEN" -d "$$DATA"); \
		BODY=$$(echo "$$RESPONSE" | sed '$$d'); \
		STATUS=$$(echo "$$RESPONSE" | tail -n 1); \
		if [ "$$STATUS" = "201" ]; then \
			printf "$(GREEN)SSH-ключ успешно добавлен в GitHub$(RESET)\n"; \
		elif [ "$$STATUS" = "422" ]; then \
			printf "$(YELLOW)Ключ уже добавлен или недопустим. Сообщение GitHub:$(RESET)\n"; \
			echo "$$BODY"; \
		else \
			printf "$(RED)Ошибка при добавлении ключа в GitHub (HTTP $$STATUS)$(RESET)\n"; \
			echo "$$BODY"; \
		fi; \
	else \
		printf "$(YELLOW)Пропускаю авто-добавление ключа. Добавьте его вручную: $(RESET)https://github.com/settings/keys\n"; \
	fi
	@printf "$(YELLOW)Проверка соединения с github.com...$(RESET)\n"; \
	ssh -T git@github.com || true

## upload_screenshots: Загрузить существующие скриншоты в App Store Connect
upload_screenshots:
	@if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
		printf "$(RED)fastlane не инициализирован в проекте$(RESET)\n"; \
		$(MAKE) setup_fastlane; \
		if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
			printf "$(RED)Нужно инициализировать fastlane перед использованием$(RESET)\n"; \
			exit 1; \
		fi; \
	fi
	@printf "$(YELLOW)Загрузка скриншотов в App Store Connect...$(RESET)\n"
	@$(BUNDLE_EXEC) fastlane upload_screenshots

## increment_build: Получить следующий номер сборки для TestFlight
increment_build:
	@printf "$(YELLOW)Информация о номерах сборки...$(RESET)\n"
	@$(BUNDLE_EXEC) fastlane get_next_build_number

## testflight: Собрать и отправить сборку в TestFlight через fastlane
testflight:
	@printf "$(YELLOW)Сборка и публикация в TestFlight...$(RESET)\n"
	@$(BUNDLE_EXEC) fastlane build_and_upload

## fastlane: Запустить меню команд fastlane
fastlane:
	@if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
		printf "$(RED)fastlane не инициализирован в проекте$(RESET)\n"; \
		$(MAKE) setup_fastlane; \
		if [ ! -d fastlane ] || [ ! -f fastlane/Fastfile ]; then \
			printf "$(RED)Нужно инициализировать fastlane перед использованием$(RESET)\n"; \
			exit 1; \
		fi; \
	fi
	@printf "$(YELLOW)Запуск меню команд fastlane...$(RESET)\n"
	@$(BUNDLE_EXEC) fastlane

.DEFAULT:
	@printf "$(RED)Неизвестная команда: 'make $@'\n$(RESET)"
	@$(MAKE) help
