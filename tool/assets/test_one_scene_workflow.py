import re
import unittest
from pathlib import Path

WORKFLOW = (
    Path(__file__).resolve().parents[2]
    / ".github"
    / "workflows"
    / "assets-process-one-scene.yml"
)


class OneSceneWorkflowKeyingDefaultTest(unittest.TestCase):
    """Push runs have no workflow_dispatch inputs, so every use needs a default."""

    def test_every_keying_pipeline_env_has_two_pass_default(self):
        text = WORKFLOW.read_text(encoding="utf-8")
        lines = [
            line.strip()
            for line in text.splitlines()
            if re.match(r"\s*KEYING_PIPELINE:\s*\$\{\{", line)
        ]
        self.assertGreaterEqual(len(lines), 2, "expected plan and process steps")
        for line in lines:
            self.assertRegex(
                line, r"inputs\.keying_pipeline\s*\|\|\s*'two-pass'", line
            )


if __name__ == "__main__":
    unittest.main()
