#!/usr/bin/env python3
"""Скаффолд нового тест-файла для Swift Testing (см. навык testing, «Анатомия тест-файла»).

Каталоги тест-таргетов — synchronized groups: файл на диске попадает в таргет
без правки project.pbxproj.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

IOS_TEST_DIR = "SwiftUI-SotkaAppTests"
WATCH_TEST_DIR = "SotkaWatch Watch AppTests"
IOS_MODULE = "SwiftUI_SotkaApp"
WATCH_MODULE = "SotkaWatch_Watch_App"

TEMPLATE = """import Testing
@testable import {module}

{main_actor}@Suite("{title}")
struct {type_name}Tests {{
    @Test("Тест не реализован")
    func placeholder() {{
        #expect(Bool(false), "Тест не реализован")
    }}
}}
"""


def build_template(type_name: str, title: str, module: str, main_actor: bool = False) -> str:
    main_actor_line = "@MainActor\n" if main_actor else ""
    return TEMPLATE.format(main_actor=main_actor_line, module=module, title=title, type_name=type_name)


def build_file_name(type_name: str, aspect: str | None) -> str:
    suffix = aspect or ""
    return f"{type_name}{suffix}Tests.swift"


def build_output_path(root: Path, target: str, dir_name: str | None, file_name: str) -> Path:
    test_dir = IOS_TEST_DIR if target == "ios" else WATCH_TEST_DIR
    path = root / test_dir
    if dir_name:
        path = path / dir_name
    return path / file_name


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Создать скелет тест-файла (Swift Testing) в каталоге тест-таргета",
    )
    parser.add_argument("--type", required=True, help="Имя тестируемого типа, например AudioPlayerService")
    parser.add_argument("--title", required=True, help="Русское название @Suite")
    parser.add_argument("--target", required=True, choices=["ios", "watch"], help="Тест-таргет")
    parser.add_argument("--aspect", default=None, help="Часть имени файла между типом и Tests (InfopostFavoriteAvailability)")
    parser.add_argument("--dir", default=None, help="Каталог внутри таргета (например Services)")
    parser.add_argument("--main-actor", action="store_true", help="Добавить @MainActor")
    parser.add_argument("--dry-run", action="store_true", help="Напечатать содержимое, ничего не писать")
    parser.add_argument("--root", default=".", help=argparse.SUPPRESS)
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    root = Path(args.root).resolve()
    module = IOS_MODULE if args.target == "ios" else WATCH_MODULE
    file_name = build_file_name(type_name=args.type, aspect=args.aspect)
    output_path = build_output_path(root=root, target=args.target, dir_name=args.dir, file_name=file_name)
    content = build_template(type_name=args.type, title=args.title, module=module, main_actor=args.main_actor)

    if args.dry_run:
        print(content, end="")
        return 0

    if output_path.exists():
        print(f"Файл уже существует, перезапись запрещена: {output_path}", file=sys.stderr)
        return 1

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(content, encoding="utf-8")
    print(f"Создан {output_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
