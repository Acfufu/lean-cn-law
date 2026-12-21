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


def workflow_permissions(header):
    """Blank lines and comments do not terminate a workflow permission block."""
    compact = "\n".join(line for line in header.splitlines()
                        if line.strip() and not line.lstrip().startswith("#"))
    return re.findall(r"^permissions:.*(?:\n[ \t].*)*", compact, re.M)


class ForkIsolationTests(unittest.TestCase):
    ci = (WORKFLOWS / "ci.yml").read_text(encoding="utf-8")
    triage = (WORKFLOWS / "triage-and-label.yml").read_text(encoding="utf-8")

    governance_path = WORKFLOWS / "pr-governance.yml"
    governance = governance_path.read_text(encoding="utf-8") if governance_path.exists() else None

    def check_ci(self, text):
        header, jobs = split_jobs(text)
        self.assertIn("\n  pull_request:\n", header)
        self.assertNotIn("pull_request_target", header)
        self.assertEqual(workflow_permissions(header),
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

    def check_label_job(self, job):
        self.assertEqual(re.findall(r"uses: (\S+)@", job), ["actions/checkout", "actions/setup-python"])
        checkout = job.split("uses: actions/checkout@")[1].split("\n      - ")[0]
        self.assertEqual(re.findall(r"^          (ref|repository|persist-credentials): (.+)$", checkout, re.M),
                         [("ref", "main"), ("persist-credentials", "false")])
        self.assertNotRegex(job, r"(?i)\b(?:git checkout|git fetch|gh pr checkout)\b")
        self.assertNotRegex(job, r"(?m)^    (permissions|environment):")

    def check_label_workflows(self, text, governance):
        header, jobs = split_jobs(text)
        self.assertIn("\n  issues:\n", header)
        self.assertIn("\n  schedule:\n", header)
        self.assertNotIn("\n  pull_request:\n", header)
        self.assertNotIn("pull_request_target", header)
        self.assertEqual(set(jobs), {"triage", "nudge-stale-drafts", "archive-done"})
        # The triage job inherits this block in both workflow layouts.
        self.assertEqual(workflow_permissions(header), [
            "permissions:\n  contents: read\n  issues: write\n  pull-requests: write"
        ])
        for name in ("nudge-stale-drafts", "archive-done"):
            self.assertIn("\n    if: github.event_name == 'schedule' && "
                          "github.repository == 'lean-cn-law/lean-cn-law'\n", jobs[name])
        self.check_label_job(jobs["triage"])
        self.assertIn('--triage-event "$GITHUB_EVENT_PATH"', jobs["triage"])
        self.assertNotIn("${{ github.event.workflow_run", jobs["triage"])
        callback = "\n  workflow_run:\n" in header
        self.assertEqual(callback, governance is None, "expected exactly one PR label handler")
        if callback:
            self.assertIn('workflows: ["Verify Lean 4 Formalization & Corpus Sync"]', header)
            return

        header, jobs = split_jobs(governance)
        self.assertEqual(set(jobs), {"resolve", "govern"})
        self.assertIn("\n  pull_request_target:\n", header)
        self.assertNotRegex(header, r"(?m)^  (pull_request|workflow_run):")
        self.assertEqual(workflow_permissions(header), [
            "permissions:\n  contents: read\n  issues: write\n  pull-requests: write\n  statuses: write"
        ])
        resolve = jobs["resolve"]
        self.assertNotRegex(resolve, r"\buses:")
        self.assertNotRegex(resolve, r"(?i)\bsecrets\b|github\s*(?:\.\s*token|\[)|toJSON\(\s*github\s*\)")
        self.assertNotRegex(resolve, r"(?i)\b(?:git checkout|git fetch|gh pr checkout)\b")
        self.assertNotRegex(resolve, r"\$\{\{\s*github\.event\.pull_request\b")
        self.assertIn("permissions: {}", resolve)
        job = jobs["govern"]
        self.assertIn("needs: resolve", job)
        conc_start = job.index("\n    concurrency:\n")
        conc_end = job.index("\n    runs-on:", conc_start)
        concurrency = job[conc_start:conc_end]
        self.assertIn("pr-governance-${{", concurrency)
        self.assertIn("github.event.pull_request.number ||", concurrency)
        self.assertIn("needs.resolve.outputs.scope ||", concurrency)
        self.assertIn("format('dispatch-{0}', github.run_id)", concurrency)
        self.assertIn("queue: max", concurrency)
        self.assertIn("cancel-in-progress: false", concurrency)
        self.assertNotIn("github.event.pull_request.head", concurrency)
        job = job[:conc_start] + job[conc_end:]
        self.check_label_job(job)
        checkout = job.split("uses: actions/checkout@")[1].split("\n      - ")[0]
        self.assertEqual(re.findall(r"^            (.+)$", checkout, re.M),
                         ["/scripts/repo_rsi_digest.py", "/reports/national_300_skeleton_index.json"])
        self.assertIn("          sparse-checkout: |\n", checkout)
        self.assertIn("          sparse-checkout-cone-mode: false\n", checkout)
        self.assertEqual(re.findall(r"secrets\.(\w+)", job), ["GITHUB_TOKEN"])
        self.assertIn("\n    runs-on: ubuntu-latest\n", job)
        self.assertIn("github.event.pull_request.draft == false", job)
        self.assertIn('--governance-event "$GITHUB_EVENT_PATH"', job)
        self.assertNotRegex(job, r"\$\{\{\s*github\.event\.pull_request\b")

    def test_repository_workflows(self):
        self.check_ci(self.ci)
        self.assertIsNotNone(self.governance)
        self.assertNotIn("\n  workflow_run:\n", self.triage)
        self.check_label_workflows(self.triage, self.governance)

    def test_missing_or_duplicate_pr_handler(self):
        marker = "\n  workflow_run:\n"
        without = self.triage.replace(marker, "\n")
        with self.assertRaisesRegex(AssertionError, "exactly one"):
            self.check_label_workflows(without, None)
        with self.assertRaisesRegex(AssertionError, "exactly one"):
            self.check_label_workflows(without.replace("\non:\n", "\non:" + marker, 1), "duplicate")

    def test_in_memory_regressions(self):
        def check_triage(text):
            self.check_label_workflows(text, self.governance)

        def check_governance(text):
            self.check_label_workflows(self.triage, text)

        cases = [
            (self.ci, self.check_ci, "contents: read", "contents: write"),
            (self.ci, self.check_ci, "contents: read", "contents: read\n\n  actions: write"),
            (self.ci, self.check_ci, "pull_request:", "pull_request_target:"),
            (self.ci, self.check_ci, "persist-credentials: false", "persist-credentials: true"),
            (self.ci, self.check_ci, "  verify-national:\n",
             "  verify-national:\n    permissions: write-all\n"),
            (self.ci, self.check_ci, "    steps:", "    env: {KEY: '${{ github.token }}'}\n    steps:"),
            (self.ci, self.check_ci, "always() && github.event_name", "always() || github.event_name"),
            (self.triage, check_triage, "contents: read", "contents: write"),
            (self.triage, check_triage, "pull-requests: write", "pull-requests: write\n\n  actions: write"),
            (self.triage, check_triage, "        run: |", "        run: |\n          gh pr checkout 1"),
            (self.triage, check_triage, "ref: main", "ref: ${{ github.event.workflow_run.head_sha }}"),
        ]
        cases.append((self.triage, check_triage, "  issues:\n", "  pull_request:\n  issues:\n"))
        if self.governance is not None:
            cases.extend([
                (self.governance, check_governance, "ref: main", "ref: other"),
                (self.governance, check_governance, "persist-credentials: false", "persist-credentials: true"),
                (self.governance, check_governance, "contents: read", "contents: write"),
                (self.governance, check_governance, "statuses: write", "statuses: write\n\n  actions: write"),
                (self.governance, check_governance, "pull_request_target:", "pull_request:"),
                (self.governance, check_governance, "ref: main",
                 "ref: ${{ github.event.pull_request.head.sha }}"),
                (self.governance, check_governance, "statuses: write", "statuses: read"),
                (self.governance, check_governance, "issues: write", "issues: write\n  contents: write"),
                (self.governance, check_governance, "            /reports/national_300_skeleton_index.json\n",
                 "            /**\n"),
                (self.governance, check_governance, "secrets.GITHUB_TOKEN", "secrets.PAT"),
                (self.governance, check_governance, "        run: |", "        run: |\n          gh pr checkout 1"),
                (self.governance, check_governance, "github.event.pull_request.number ||",
                 "github.run_id ||"),
                (self.governance, check_governance, "needs.resolve.outputs.scope ||",
                 "github.run_id ||"),
                (self.governance, check_governance, "queue: max", "queue: single"),
                (self.governance, check_governance, "permissions: {}", "permissions: write-all"),
                (self.governance, check_governance, "needs: resolve", "needs: other"),
            ])
        for text, check, before, after in cases:
            with self.subTest(change=before):
                self.assertIn(before, text)
                with self.assertRaises(AssertionError):
                    check(text.replace(before, after, 1))
