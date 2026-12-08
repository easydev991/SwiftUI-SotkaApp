# Безопасное извлечение опционалов

- Запрет `!` (force unwrap) проверяется линтом (`force_unwrapping`, см. `make check`).
- В тестах опционалы разворачиваются только через `try #require(optionalValue)`.
