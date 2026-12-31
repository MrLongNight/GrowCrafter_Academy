import tempfile
import unittest
from pathlib import Path

from check_l10n_parity import check_compliance, check_parity, load_arb, placeholders


class L10nParityTests(unittest.TestCase):
    def test_matching_keys_and_icu_placeholders_pass(self):
        de = {"items": "{count, plural, =0{Keine} one{{count} Eintrag} other{{count} Einträge}}"}
        en = {"items": "{count, plural, =0{None} one{{count} item} other{{count} items}}"}
        self.assertEqual(check_parity(de, en), [])
        self.assertEqual(placeholders(de["items"]), placeholders(en["items"]))

    def test_missing_keys_are_reported_both_directions(self):
        self.assertEqual(
            check_parity({"only_de": "Text"}, {"only_en": "Text"}),
            ["missing in EN: only_de", "missing in DE: only_en"],
        )

    def test_empty_text_and_placeholder_mismatch_are_reported(self):
        errors = check_parity({"empty": "  ", "value": "Hallo {name}"}, {"empty": "", "value": "Hello {user}"})
        self.assertEqual(len(errors), 2)
        self.assertTrue(any("must not be empty" in error for error in errors))
        self.assertTrue(any("placeholders differ" in error for error in errors))

    def test_forbidden_commercial_wording_is_reported(self):
        errors = check_compliance({"EN": {"cta": "Order weed for delivery"}})
        self.assertEqual(len(errors), 1)
        self.assertIn("forbidden wording", errors[0])

    def test_forbidden_wording_in_arb_identifier_is_reported(self):
        errors = check_compliance({"EN": {"sell_action": "Continue"}})
        self.assertEqual(len(errors), 1)
        self.assertIn("(key)", errors[0])
        self.assertIn("sell", errors[0])

    def test_metadata_is_excluded_when_loading_arb(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "sample.arb"
            path.write_text('{"@@locale":"de","title":"Titel","@title":{"description":"Label"}}', encoding="utf-8")
            self.assertEqual(load_arb(path), {"title": "Titel"})


if __name__ == "__main__":
    unittest.main()
