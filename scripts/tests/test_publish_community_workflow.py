"""Regression tests for .github/workflows/publish-community.yml."""

from __future__ import annotations

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import textwrap
import unittest


ROOT = Path(__file__).resolve().parents[2]
WORKFLOW_PATH = ROOT / ".github" / "workflows" / "publish-community.yml"


class PublishCommunityWorkflowTests(unittest.TestCase):
    def setUp(self) -> None:
        self.raw = WORKFLOW_PATH.read_bytes()
        self.text = self.raw.decode("utf-8")

    def test_utf8_no_bom_and_lf(self) -> None:
        self.assertFalse(self.raw.startswith(b"\xef\xbb\xbf"))
        self.assertNotIn(b"\r\n", self.raw)

    def test_yaml_parses_cleanly_when_pyyaml_available(self) -> None:
        try:
            import yaml  # type: ignore[import-not-found]
        except ImportError:
            self.skipTest("PyYAML not installed")
        doc = yaml.safe_load(self.text)
        self.assertIsInstance(doc, dict)
        # PyYAML 1.1 loads bare `on` as boolean True.
        triggers = doc.get("on", doc.get(True))
        self.assertIsInstance(triggers, dict)
        self.assertEqual(triggers["push"]["branches"], ["main"])
        self.assertIn("workflow_dispatch", triggers)
        self.assertEqual(doc["permissions"], {})
        self.assertEqual(
            doc["concurrency"],
            {"group": "publish-community", "cancel-in-progress": False},
        )
        job = doc["jobs"]["publish"]
        self.assertEqual(job["environment"], "generated-sync")
        self.assertEqual(job["runs-on"], "ubuntu-latest")

    def test_triggers_scope_and_least_privilege_guards(self) -> None:
        self.assertIn("push:\n    branches: [main]\n", self.text)
        self.assertIn("workflow_dispatch:\n", self.text)
        self.assertIn("permissions: {}\n", self.text)
        self.assertIn("group: publish-community\n", self.text)
        self.assertIn("cancel-in-progress: false\n", self.text)
        self.assertIn(
            "github.ref == 'refs/heads/main' && github.repository == 'lean-cn-law/lean-cn-law'",
            self.text,
        )
        self.assertIn("environment: generated-sync\n", self.text)
        self.assertIn("client-id: ${{ vars.PAGES_APP_CLIENT_ID }}\n", self.text)
        self.assertIn("private-key: ${{ secrets.PAGES_APP_PRIVATE_KEY }}\n", self.text)
        self.assertIn("owner: lean-cn-law\n", self.text)
        self.assertIn("repositories: lean-cn-law.github.io\n", self.text)
        self.assertIn("permission-actions: write\n", self.text)
        self.assertNotIn("SYNC_APP_PRIVATE_KEY", self.text)
        self.assertNotIn("actions/checkout", self.text)

    @unittest.skipUnless(os.name == "posix" and shutil.which("bash"), "GitHub Linux runner")
    def test_deployment_conclusion_exit_codes(self) -> None:
        script = textwrap.dedent(self.text.split("run: |\n")[-1])
        stub = 'gh() { if [[ "$*" == *dispatches* ]]; then echo 42; else echo "$RESULT"; fi; }\n'
        with tempfile.TemporaryDirectory() as tmp:
            summary = Path(tmp) / "summary.md"
            env = dict(os.environ, GITHUB_STEP_SUMMARY=str(summary))
            for result, expected in (("success", 0), ("failure", 1), ("cancelled", 1)):
                proc = subprocess.run(
                    ["bash", "-ec", stub + script],
                    cwd=tmp,
                    env={**env, "RESULT": result},
                    capture_output=True,
                    text=True,
                )
                self.assertEqual(proc.returncode, expected, proc.stderr)
            self.assertIn(
                "https://github.com/lean-cn-law/lean-cn-law.github.io/actions/runs/42",
                summary.read_text(encoding="utf-8"),
            )

    @unittest.skipUnless(os.name == "posix" and shutil.which("bash"), "GitHub Linux runner")
    def test_transient_run_lookup_404_is_retried(self) -> None:
        script = textwrap.dedent(self.text.split("run: |\n")[-1])
        stub = textwrap.dedent(
            """\
            gh() {
              if [[ "$*" == *dispatches* ]]; then echo 42; return 0; fi
              count=$(cat "$STATE" 2>/dev/null || echo 0)
              count=$((count + 1))
              echo "$count" > "$STATE"
              if [ "$count" -le 2 ]; then
                echo "gh: Not Found (HTTP 404)" >&2
                return 1
              fi
              echo success
            }
            sleep() { :; }
            """
        )
        with tempfile.TemporaryDirectory() as tmp:
            state = Path(tmp) / "count"
            summary = Path(tmp) / "summary.md"
            env = dict(os.environ, GITHUB_STEP_SUMMARY=str(summary), STATE=str(state))
            proc = subprocess.run(
                ["bash", "-ec", stub + script],
                cwd=tmp,
                env=env,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr)
            self.assertEqual(state.read_text(encoding="utf-8").strip(), "3")
            self.assertIn(
                "https://github.com/lean-cn-law/lean-cn-law.github.io/actions/runs/42",
                summary.read_text(encoding="utf-8"),
            )

    @unittest.skipUnless(os.name == "posix" and shutil.which("bash"), "GitHub Linux runner")
    def test_persistent_run_lookup_failure_exits_nonzero(self) -> None:
        script = textwrap.dedent(self.text.split("run: |\n")[-1])
        stub = textwrap.dedent(
            """\
            gh() {
              if [[ "$*" == *dispatches* ]]; then echo 42; return 0; fi
              count=$(cat "$STATE" 2>/dev/null || echo 0)
              echo $((count + 1)) > "$STATE"
              echo "gh: Not Found (HTTP 404)" >&2
              return 1
            }
            sleep() { :; }
            """
        )
        with tempfile.TemporaryDirectory() as tmp:
            state = Path(tmp) / "count"
            summary = Path(tmp) / "summary.md"
            env = dict(os.environ, GITHUB_STEP_SUMMARY=str(summary), STATE=str(state))
            proc = subprocess.run(
                ["bash", "-ec", stub + script],
                cwd=tmp,
                env=env,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 1)
            self.assertEqual(state.read_text(encoding="utf-8").strip(), "6")
            self.assertIn("Unable to read website deployment run 42", proc.stdout)


if __name__ == "__main__":
    unittest.main()
