import unittest

from validate_exported_formats import validate_exports

VALID = {
    "ebook": {"format": "ebook", "metadata": {"id": "course", "title": "Kurs", "reviewStatus": "needsReview", "learningGoals": [], "sources": ["source"]}, "sections": [{"title": "Intro", "content": "Text"}, {"title": "Ende", "content": "Mehr"}]},
    "weedify": {"format": "podcast", "metadata": {"id": "course", "title": "Kurs", "reviewStatus": "needsReview", "learningGoals": [], "sources": ["source"]}, "script": [{"speaker": "Host", "text": "Text"}], "chapters": [{"title": "Intro", "marker": 0}, {"title": "Ende", "marker": 1}]},
    "weedtube": {"format": "video", "metadata": {"id": "course", "title": "Kurs", "reviewStatus": "needsReview", "learningGoals": [], "sources": ["source"]}, "scenes": [{"scene": 1, "heading": "Intro", "narration": "Text"}, {"scene": 2, "heading": "Ende", "narration": "Mehr"}]},
}


class ValidateExportedFormatsTest(unittest.TestCase):
    def test_accepts_valid_three_format_export(self):
        self.assertEqual(validate_exports(VALID), [])

    def test_rejects_missing_format(self):
        result = validate_exports({"ebook": VALID["ebook"]})
        self.assertTrue(any("exactly ebook" in error for error in result))

    def test_rejects_approved_status(self):
        data = {key: dict(value, metadata=dict(value["metadata"], reviewStatus="approved")) for key, value in VALID.items()}
        self.assertTrue(any("never be set to approved" in error for error in validate_exports(data)))

    def test_rejects_out_of_order_chapters_and_scenes(self):
        data = {key: dict(value) for key, value in VALID.items()}
        data["weedify"] = dict(VALID["weedify"], chapters=list(reversed(VALID["weedify"]["chapters"])))
        data["weedtube"] = dict(VALID["weedtube"], scenes=list(reversed(VALID["weedtube"]["scenes"])))
        errors = validate_exports(data)
        self.assertTrue(any("chapter markers" in error for error in errors))
        self.assertTrue(any("scene numbers" in error for error in errors))

    def test_rejects_metadata_drift(self):
        data = {key: dict(value) for key, value in VALID.items()}
        data["weedtube"] = dict(VALID["weedtube"], metadata=dict(VALID["weedtube"]["metadata"], id="other"))
        self.assertTrue(any("differs between formats" in error for error in validate_exports(data)))


if __name__ == "__main__":
    unittest.main()
