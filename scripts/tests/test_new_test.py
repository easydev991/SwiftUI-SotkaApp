import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from scripts.new_test import (
    IOS_TEST_DIR,
    WATCH_TEST_DIR,
    build_file_name,
    build_output_path,
    build_template,
    parse_args,
)

SCRIPT = Path(__file__).resolve().parents[1] / "new_test.py"


def run_script(*args: str, cwd: Path | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [sys.executable, str(SCRIPT), *args],
        capture_output=True,
        text=True,
        cwd=str(cwd) if cwd else None,
        check=False,
    )


class NewTestScriptTests(unittest.TestCase):
    def test_template_contains_required_parts(self) -> None:
        template = build_template(type_name="AudioPlayerService", title="Сервис аудиоплеера", module="SwiftUI_SotkaApp")

        self.assertIn("import Testing", template)
        self.assertIn('@Suite("Сервис аудиоплеера")', template)
        self.assertIn('@Test("', template)
        self.assertIn("@testable import SwiftUI_SotkaApp", template)
        self.assertNotIn("@MainActor", template)

    def test_template_with_main_actor_adds_attribute(self) -> None:
        template = build_template(type_name="StatusManager", title="Менеджер статусов", module="SwiftUI_SotkaApp", main_actor=True)

        self.assertIn("@MainActor", template)

    def test_file_name_uses_type_and_aspect(self) -> None:
        self.assertEqual(build_file_name(type_name="Infopost", aspect=None), "InfopostTests.swift")
        self.assertEqual(build_file_name(type_name="Infopost", aspect="FavoriteAvailability"), "InfopostFavoriteAvailabilityTests.swift")

    def test_output_path_respects_target_and_dir(self) -> None:
        self.assertEqual(
            build_output_path(root=Path("/repo"), target="ios", dir_name=None, file_name="FooTests.swift"),
            Path("/repo") / IOS_TEST_DIR / "FooTests.swift",
        )
        self.assertEqual(
            build_output_path(root=Path("/repo"), target="watch", dir_name="Services", file_name="FooTests.swift"),
            Path("/repo") / WATCH_TEST_DIR / "Services" / "FooTests.swift",
        )

    def test_parse_args_rejects_unknown_target(self) -> None:
        with self.assertRaises(SystemExit):
            parse_args(["--type", "Foo", "--title", "Фу", "--target", "macos"])

    def test_existing_file_is_not_overwritten(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            target_file = root / IOS_TEST_DIR / "FooTests.swift"
            target_file.parent.mkdir(parents=True)
            target_file.write_text("// существующее содержимое", encoding="utf-8")

            completed = run_script(
                "--type", "Foo", "--title", "Фу", "--target", "ios", "--root", str(root),
            )

            self.assertNotEqual(completed.returncode, 0)
            self.assertEqual(target_file.read_text(encoding="utf-8"), "// существующее содержимое")

    def test_help_prints_usage(self) -> None:
        completed = run_script("--help")

        self.assertEqual(completed.returncode, 0)
        self.assertIn("usage", completed.stdout.lower())

    def test_dry_run_writes_nothing(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)

            completed = run_script(
                "--type", "Foo", "--title", "Фу", "--target", "ios", "--dry-run", "--root", str(root),
            )

            self.assertEqual(completed.returncode, 0)
            self.assertFalse((root / IOS_TEST_DIR / "FooTests.swift").exists())
            self.assertIn('@Suite("Фу")', completed.stdout)


if __name__ == "__main__":
    unittest.main()
