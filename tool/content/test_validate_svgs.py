import tempfile
import unittest
from pathlib import Path

from validate_svgs import validate_directory, validate_svg


VALID = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">
<title>Example</title>
<desc>Accessible example.</desc>
<rect width="10" height="10"/>
</svg>
"""


class ValidateSvgTests(unittest.TestCase):
    def write_svg(self, directory: Path, content: str | bytes = VALID) -> Path:
        path = directory / "sample.svg"
        path.write_bytes(content.encode("utf-8") if isinstance(content, str) else content)
        return path

    def test_valid_accessible_svg_passes(self):
        with tempfile.TemporaryDirectory() as temporary:
            path = self.write_svg(Path(temporary))
            self.assertEqual(validate_svg(path), [])

    def test_malformed_xml_and_invalid_viewbox_are_reported(self):
        with tempfile.TemporaryDirectory() as temporary:
            path = self.write_svg(Path(temporary), "<svg><title>Broken</svg>\n")
            self.assertTrue(any("malformed XML" in error for error in validate_svg(path)))

            path = self.write_svg(
                Path(temporary),
                VALID.replace('viewBox="0 0 10 10"', 'viewBox="0 0 -1 10"'),
            )
            self.assertTrue(any("positive" in error for error in validate_svg(path)))

    def test_accessibility_elements_are_required(self):
        with tempfile.TemporaryDirectory() as temporary:
            path = self.write_svg(
                Path(temporary),
                VALID.replace("<title>Example</title>", "").replace(
                    "<desc>Accessible example.</desc>", ""
                ),
            )
            errors = validate_svg(path)
            self.assertTrue(any("title" in error for error in errors))
            self.assertTrue(any("desc" in error for error in errors))

    def test_script_and_external_references_are_rejected(self):
        with tempfile.TemporaryDirectory() as temporary:
            content = VALID.replace(
                '<rect width="10" height="10"/>',
                '<script>alert(1)</script><image href="https://example.org/a.svg"/>',
            )
            errors = validate_svg(self.write_svg(Path(temporary), content))
            self.assertTrue(any("script" in error for error in errors))
            self.assertTrue(any("external URL" in error for error in errors))

    def test_utf8_and_lf_line_endings_are_enforced(self):
        with tempfile.TemporaryDirectory() as temporary:
            path = self.write_svg(Path(temporary), VALID.replace("\n", "\r\n"))
            self.assertTrue(any("LF" in error for error in validate_svg(path)))
            path.write_bytes(b"\xff\xfe")
            self.assertTrue(any("UTF-8" in error for error in validate_svg(path)))

    def test_directory_checks_all_svg_files(self):
        with tempfile.TemporaryDirectory() as temporary:
            directory = Path(temporary)
            self.write_svg(directory)
            (directory / "bad.svg").write_text("<svg/>\n", encoding="utf-8")
            self.assertTrue(validate_directory(directory))


if __name__ == "__main__":
    unittest.main()
