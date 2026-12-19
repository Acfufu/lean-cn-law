"""Offline regression for the reviewed workflow layout, not a YAML security scanner."""

from pathlib import Path
import re
import unittest


WORKFLOWS = Path(__file__).resolve().parents[2] / ".github" / "workflows"


def split_jobs(text):
    """Keep checks local to each job. Fail on layout changes instead of skipping a job."""
    header, jobs = text.split("\njobs:\n")
    parts = re.split(r"^  ([\w-]+): *$", jobs, flags=re.MULTILINE)
    names = parts[1::2]
    if len(set(names)) != len(names):
        raise ValueError("duplicate job")
    return header, dict(zip(names, parts[2::2]))


class ForkIsolationTests(unittest.TestCase):
    ci = (WORKFLOWS / "ci.yml").read_text(encoding="utf-8")
    triage = (WORKFLOWS / "triage-and-label.yml").read_text(encoding="utf-8")
    governance = (WORKFLOWS / "pr-governance.yml").read_text(encoding="utf-8")

    def check_ci(self, text):
        header, jobs = split_jobs(text)
        self.assertIn("\n  pull_request:\n", header)
        self.assertNotIn("pull_request_target", header)
        self.assertEqual(re.findall(r"^permissions:.*(?:\n  .+)*", header, re.M),
                         ["permissions:\n  contents: read"])
        self.assertEqual(set(jobs), {"verify", "verify-national", "report-sync-results"})
        for name in ("verify", "verify-national"):
            job = jobs[name]
            self.assertIn("\n    runs-on: ubuntu-latest\n", job)
            self.assertNotRegex(job, r"(?m)^    (permissions|environment):")
            self.assertNotRegex(header + job, r"(?i)\bsecrets\b|github\s*(?:\.\s*token|\[)|toJSON\(\s*github\s*\)")
            self.assertEqual(job.count("actions/checkout@"), 1)
            self.assertRegex(job, r"uses: actions/checkout@\S+\n        with:\n          persist-credentials: false\n")
            self.assertEqual(job.count("persist-credentials:"), 1)

        report = jobs["report-sync-results"]
        guard = report.split("\n    if: >-\n")[1].split("\n    runs-on:")[0]
        self.assertEqual(" ".join(guard.split()),
                         "always() && github.event_name == 'workflow_dispatch' && "
                         "(github.ref == 'refs/heads/bot/sync-contributors' || "
                         "github.ref == 'refs/heads/bot/sync-status')")
        self.assertNotRegex(report, r"\buses:")
        self.assertIn("\n    permissions:\n      statuses: write\n    steps:", report)

    def check_callback(self, text):
        header, jobs = split_jobs(text)
        self.assertIn("\n  issues:\n", header)
        self.assertIn("\n  schedule:\n", header)
        self.assertNotIn("\n  workflow_run:\n", header)
        self.assertNotIn("\n  pull_request:\n", header)
        self.assertNotIn("pull_request_target", header)
        self.assertEqual(set(jobs), {"triage", "nudge-stale-drafts", "archive-done"})
        for name in ("nudge-stale-drafts", "archive-done"):
            self.assertIn("\n    if: github.event_name == 'schedule' && "
                          "github.repository == 'lean-cn-law/lean-cn-law'\n", jobs[name])
        triage = jobs["triage"]
        self.assertEqual(re.findall(r"uses: (\S+)@", triage), ["actions/checkout", "actions/setup-python"])
        checkout = triage.split("uses: actions/checkout@")[1].split("\n      - ")[0]
        self.assertEqual(re.findall(r"^          (ref|repository|persist-credentials): (.+)$", checkout, re.M),
                         [("ref", "main"), ("persist-credentials", "false")])
        self.assertNotRegex(triage, r"(?i)\b(?:git checkout|git fetch|gh pr checkout)\b")
        self.assertIn('--triage-event "$GITHUB_EVENT_PATH"', triage)
        self.assertNotIn("${{ github.event.workflow_run", triage)

    def check_governance(self, text):
        header, jobs = split_jobs(text)
        self.assertIn("\n  pull_request_target:\n", header)
        self.assertNotIn("\n  pull_request:\n", header)
        self.assertEqual(re.findall(r"^permissions:.*(?:\n  .+)*", header, re.M),
                         ["permissions:\n  contents: read\n  issues: write\n"
                          "  pull-requests: write\n  statuses: write"])
        self.assertEqual(set(jobs), {"govern"})
        govern = jobs["govern"]
        self.assertEqual(re.findall(r"uses: (\S+)@", govern), ["actions/checkout", "actions/setup-python"])
        checkout = govern.split("uses: actions/checkout@")[1].split("\n      - ")[0]
        self.assertEqual(re.findall(r"^          (ref|repository|persist-credentials): (.+)$", checkout, re.M),
                         [("ref", "main"), ("persist-credentials", "false")])
        self.assertIn("          sparse-checkout: |\n"
                      "            /scripts/repo_rsi_digest.py\n"
                      "            /reports/national_300_skeleton_index.json\n", checkout)
        self.assertNotRegex(govern, r"(?i)\b(?:git checkout|git fetch|gh pr checkout)\b")
        self.assertIn('--governance-event "$GITHUB_EVENT_PATH"', govern)
        self.assertEqual(re.findall(r"secrets\.(\w+)", govern), ["GITHUB_TOKEN"])

    def test_repository_workflows(self):
        self.check_ci(self.ci)
        self.check_callback(self.triage)
        self.check_governance(self.governance)

    def test_in_memory_regressions(self):
        for text, check, before, after in (
            (self.ci, self.check_ci, "contents: read", "contents: write"),
            (self.ci, self.check_ci, "pull_request:", "pull_request_target:"),
            (self.ci, self.check_ci, "persist-credentials: false", "persist-credentials: true"),
            (self.ci, self.check_ci, "  verify-national:\n",
             "  verify-national:\n    permissions: write-all\n"),
            (self.ci, self.check_ci, "    steps:", "    env: {KEY: '${{ github.token }}'}\n    steps:"),
            (self.ci, self.check_ci, "always() && github.event_name", "always() || github.event_name"),
            (self.triage, self.check_callback, "        run: |", "        run: |\n          gh pr checkout 1"),
            (self.triage, self.check_callback, "  issues:\n", "  pull_request:\n  issues:\n"),
            (self.governance, self.check_governance, "pull_request_target:", "pull_request:"),
            (self.governance, self.check_governance, "ref: main",
             "ref: ${{ github.event.pull_request.head.sha }}"),
            (self.governance, self.check_governance, "persist-credentials: false", "persist-credentials: true"),
            (self.governance, self.check_governance, "statuses: write", "statuses: read"),
            (self.governance, self.check_governance, "issues: write", "issues: write\n  contents: write"),
            (self.governance, self.check_governance, "            /reports/national_300_skeleton_index.json\n",
             "            /**\n"),
            (self.governance, self.check_governance, "secrets.GITHUB_TOKEN", "secrets.PAT"),
            (self.governance, self.check_governance, "        run: |", "        run: |\n          gh pr checkout 1"),
        ):
            with self.subTest(change=before):
                self.assertIn(before, text)
                with self.assertRaises(AssertionError):
                    check(text.replace(before, after, 1))
