#!/usr/bin/env python3
"""Unit tests for tools/character_factory/kaggle/kernel_provenance.py."""

from __future__ import annotations

import hashlib
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import kernel_provenance as prov  # noqa: E402

SHA_A = "a" * 64
SHA_B = "b" * 64
KERNEL_SOURCE = (
    'EXPECTED_INPUT_SHA = "__EXPECTED_SHA__"\n'
    'REQUEST_ID = "__REQUEST_ID__"\n'
)


class TestKernelProvenance(unittest.TestCase):
    def test_sha256_file_matches_hashlib(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "apose_trellis2_1024.png"
            payload = b"\x89PNG\r\n\x1a\n" + bytes(range(256)) * 8
            path.write_bytes(payload)
            self.assertEqual(prov.sha256_file(path), hashlib.sha256(payload).hexdigest())

    def test_inject_replaces_both_placeholders_once(self) -> None:
        injected = prov.inject_provenance(KERNEL_SOURCE, expected_sha=SHA_A.upper(), request_id="char-15f-c01-face-v1")
        self.assertIn(f'EXPECTED_INPUT_SHA = "{SHA_A}"', injected)
        self.assertIn('REQUEST_ID = "char-15f-c01-face-v1"', injected)
        self.assertNotIn(prov.SHA256_PLACEHOLDER, injected)
        self.assertNotIn(prov.REQUEST_PLACEHOLDER, injected)

    def test_inject_rejects_bad_inputs_and_missing_placeholders(self) -> None:
        with self.assertRaises(ValueError):
            prov.inject_provenance(KERNEL_SOURCE, expected_sha="abc", request_id="req-1")
        with self.assertRaises(ValueError):
            prov.inject_provenance(KERNEL_SOURCE, expected_sha=SHA_A, request_id="")
        with self.assertRaises(ValueError):
            prov.inject_provenance(KERNEL_SOURCE, expected_sha=SHA_A, request_id="bad id!")
        with self.assertRaises(ValueError):
            prov.inject_provenance(KERNEL_SOURCE + 'X = "__EXPECTED_SHA__"\n', expected_sha=SHA_A, request_id="req-1")
        with self.assertRaises(ValueError):
            prov.inject_provenance("EXPECTED = 1\n", expected_sha=SHA_A, request_id="req-1")

    def test_verify_report_accepts_matching_request_and_sha(self) -> None:
        report = {"request_id": "req-42", "input_sha256": SHA_A}
        self.assertEqual(prov.verify_report(report, expected_request_id="req-42", expected_sha=SHA_A), report)

    def test_verify_report_rejects_stale_request_or_sha(self) -> None:
        report = {"request_id": "req-old", "input_sha256": SHA_A}
        with self.assertRaises(ValueError):
            prov.verify_report(report, expected_request_id="req-new")
        with self.assertRaises(ValueError):
            prov.verify_report(report, expected_request_id="req-old", expected_sha=SHA_B)
        with self.assertRaises(ValueError):
            prov.verify_report({}, expected_request_id="req-old")
        with self.assertRaises(ValueError):
            prov.verify_report(report, expected_request_id="")


if __name__ == "__main__":
    unittest.main()
