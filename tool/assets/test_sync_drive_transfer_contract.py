"""Source-level guard for the Drive transfer module's import contract."""
import ast
import unittest
from pathlib import Path


class DriveTransferSourceTests(unittest.TestCase):
    def test_module_parses_and_exposes_recursive_download_contract(self):
        source = Path(__file__).with_name("sync_drive_transfer.py").read_text(encoding="utf-8")
        tree = ast.parse(source, filename="sync_drive_transfer.py")
        functions = {
            node.name for node in tree.body
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef))
        }
        self.assertTrue(
            {"_iter_drive_files", "_write_download_file", "resolve_transfer_target", "_merge_repository_mapping"}
            <= functions
        )


if __name__ == "__main__":
    unittest.main()
