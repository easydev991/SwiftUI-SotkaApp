import unittest

from scripts.check_localization import CATALOG_PATHS, check_catalog


class CheckLocalizationTests(unittest.TestCase):
    def test_key_without_ru_is_reported(self) -> None:
        catalog = {
            "strings": {
                "Only English": {
                    "localizations": {
                        "en": {"stringUnit": {"state": "translated", "value": "Only English"}},
                    },
                },
            },
        }

        missing = check_catalog(catalog, name="Localizable.xcstrings")

        self.assertEqual(missing, ["Localizable.xcstrings: Only English: нет ru"])

    def test_missing_en_is_reported(self) -> None:
        catalog = {
            "strings": {
                "Только русский": {
                    "localizations": {
                        "ru": {"stringUnit": {"state": "translated", "value": "Только русский"}},
                    },
                },
            },
        }

        missing = check_catalog(catalog, name="Localizable.xcstrings")

        self.assertEqual(missing, ["Localizable.xcstrings: Только русский: нет en"])

    def test_full_catalog_passes(self) -> None:
        catalog = {
            "strings": {
                "Ключ": {
                    "localizations": {
                        "en": {"stringUnit": {"state": "translated", "value": "Key"}},
                        "ru": {"stringUnit": {"state": "translated", "value": "Ключ"}},
                    },
                },
            },
        }

        self.assertEqual(check_catalog(catalog, name="Localizable.xcstrings"), [])

    def test_should_translate_false_is_skipped(self) -> None:
        catalog = {
            "strings": {
                "%@": {
                    "shouldTranslate": False,
                    "localizations": {
                        "en": {"stringUnit": {"state": "translated", "value": "%@"}},
                    },
                },
            },
        }

        self.assertEqual(check_catalog(catalog, name="Localizable.xcstrings"), [])

    def test_catalog_paths_cover_three_targets(self) -> None:
        self.assertEqual(len(CATALOG_PATHS), 3)


if __name__ == "__main__":
    unittest.main()
