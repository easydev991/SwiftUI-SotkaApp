#!/usr/bin/env python3
"""Проверка локализации: у каждого переводимого ключа должны быть переводы ru и en.

Обходит Localizable.xcstrings приложения, SWUtils и SWDesignSystem.
Ключи с shouldTranslate: false пропускает — переводу не подлежат.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

CATALOG_PATHS = (
    "SwiftUI-SotkaApp/SupportingFiles/Localizable.xcstrings",
    "SwiftUI-SotkaApp/Libraries/SWUtils/Sources/SWUtils/Localizable.xcstrings",
    "SwiftUI-SotkaApp/Libraries/SWDesignSystem/Sources/SWDesignSystem/Localizable.xcstrings",
)
REQUIRED_LOCALES = ("ru", "en")


def check_catalog(catalog: dict, name: str) -> list[str]:
    strings = catalog.get("strings", {})
    missing: list[str] = []
    for key, entry in strings.items():
        if entry.get("shouldTranslate") is False:
            continue
        localizations = entry.get("localizations", {})
        for locale in REQUIRED_LOCALES:
            if locale not in localizations:
                missing.append(f"{name}: {key}: нет {locale}")
    return missing


def check_all(root: Path) -> list[str]:
    missing: list[str] = []
    for relative_path in CATALOG_PATHS:
        catalog_path = root / relative_path
        if not catalog_path.exists():
            missing.append(f"{relative_path}: файл не найден")
            continue
        try:
            catalog = json.loads(catalog_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as error:
            missing.append(f"{relative_path}: невалидный JSON: {error}")
            continue
        missing.extend(check_catalog(catalog, name=relative_path))
    return missing


def main() -> int:
    parser = argparse.ArgumentParser(description="Проверяет, что у переводимых ключей есть переводы ru и en")
    parser.add_argument("--root", default=".", help="Путь к корню проекта")
    args = parser.parse_args()

    missing = check_all(Path(args.root).resolve())
    for line in missing:
        print(line, file=sys.stderr)
    if missing:
        print(f"Найдено ключей без перевода: {len(missing)}", file=sys.stderr)
        return 1
    print("Локализация полная: у всех переводимых ключей есть ru и en")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
