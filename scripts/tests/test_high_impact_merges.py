"""Replay self-merge evidence offline."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import audit_high_impact_merges as audit  # noqa: E402

HEAD = "a" * 40
BEFORE = "2026-12-01T10:00:00Z"
MERGED = "2026-12-01T11:00:00Z"
AFTER = "2026-12-01T12:00:00Z"
BODY = f"""### Independent PR Audit (`{HEAD}`)
**Scope**: G
**High-Impact**: REQUIRED
- **Intent**: PASS — example
- **System**: PASS — example
- **Safety**: PASS — example
- **G**: PASS — example
- **High-Impact**: PASS — example
**VERDICT: CONVERGED**"""


def review(**changes):
    item = dict(author={"login": "other", "__typename": "User"}, commit={"oid": HEAD},
                body=BODY, state="COMMENTED", submittedAt=BEFORE, updatedAt=BEFORE,
                url="https://example.org/review")
    return {**item, **changes}


def pr(*reviews):
    return dict(author={"login": "Author"}, mergedBy={"login": "author"}, mergedAt=MERGED,
                headRefOid=HEAD, files=dict(nodes=[{"path": ".agents/skills/README.md"}],
                                           pageInfo={"hasNextPage": False}),
                reviews=dict(nodes=list(reviews), pageInfo={"hasPreviousPage": False}))


class TestMergeAudit(unittest.TestCase):
    def test_only_premerge_evidence(self):
        for node in [pr(), pr(review(submittedAt=AFTER, updatedAt=AFTER))]:
            self.assertEqual(audit.classify(node)["status"], "NO_PREMERGE_REVIEW")
        result = audit.classify(pr(review(), review(submittedAt=AFTER, updatedAt=AFTER)))
        self.assertEqual(result["status"], "EVIDENCE_FOUND")
        self.assertEqual(result["reviewsBeforeMerge"], ["https://example.org/review"])

    def test_wrong_version_or_non_independent(self):
        for item in [review(commit={"oid": "b" * 40}), review(body=BODY.replace(HEAD, "b" * 40)),
                     review(author={"login": "author", "__typename": "User"}),
                     review(author={"login": "robot", "__typename": "Bot"}),
                     review(state="APPROVED", body=""), review(state="CHANGES_REQUESTED")]:
            with self.subTest(item=item):
                self.assertEqual(audit.classify(pr(item))["status"], "CHECK_EVIDENCE")
        node = pr(review(), review(state="CHANGES_REQUESTED"))
        self.assertEqual(audit.classify(node)["status"], "CHECK_EVIDENCE")

    def test_uncertain_timeline(self):
        for change in [dict(updatedAt=AFTER), dict(submittedAt=MERGED), dict(author=None),
                       dict(state="DISMISSED"), dict(submittedAt=None)]:
            self.assertEqual(audit.classify(pr(review(**change)))["status"], "INCOMPLETE")

    def test_scope_and_pagination(self):
        node = pr()
        node["reviews"]["pageInfo"]["hasPreviousPage"] = True
        self.assertEqual(audit.classify(node)["status"], "INCOMPLETE")
        node["files"]["nodes"][0]["path"] = "README.md"
        self.assertEqual(audit.classify(node)["status"], "OUT_OF_SCOPE")
        node["files"]["pageInfo"]["hasNextPage"] = True
        self.assertEqual(audit.classify(node)["status"], "INCOMPLETE")
        self.assertEqual(audit.classify(dict(node, mergedBy={"login": "other"}))["status"], "NOT_SELF_MERGED")
        self.assertEqual(audit.classify(dict(node, mergedAt=None))["status"], "NOT_MERGED")

    def test_legacy_approval_does_not_hide_verified_high_impact_audit(self):
        legacy = f"""### Independent 3-Track Audit (`{HEAD}`)

- **Track 1 法源与条件** PASS　核对示例条文。
- **Track 2 工程与内核** PASS　核对示例测试。
- **Track 3 双语与链接** PASS　核对示例链接。

**VERDICT: CONVERGED**"""
        item = review(author={"login": "second", "__typename": "User"}, state="APPROVED", body=legacy)
        self.assertEqual(audit.classify(pr(item))["status"], "CHECK_EVIDENCE")
        for pair in ((review(), item), (item, review())):
            self.assertEqual(audit.classify(pr(*pair))["status"], "EVIDENCE_FOUND")

    def test_approved_audit_body_is_independent_of_vote(self):
        # Reduced pre-merge reviews #2043 (6372550079) and #2443 (6386343157).
        for number, head, scope, signature in (
            (2043, "5c9e6530c2db91bb81dc57d22ed6f115e3b14618", "S, E", "\r\n"),
            (2443, "46eaf5e3203cb98795e2704cb61d889e7ab6446d", "E, W",
             "\n\n<sub>reviewer · Codex 辅助独立审查</sub>"),
        ):
            with self.subTest(number=number):
                tracks = "\n".join(f"- **{key}**: PASS — checked" for key in scope.split(", "))
                body = BODY.replace(HEAD, head).replace("Scope**: G", "Scope**: " + scope)
                body = body.replace("- **G**: PASS — example", tracks) + signature
                item = review(state="APPROVED", commit={"oid": head}, body=body)
                node = dict(pr(item), headRefOid=head)
                self.assertEqual(audit.classify(node)["status"], "EVIDENCE_FOUND")

    def test_approval_cannot_bypass_audit_requirements(self):
        ordinary = BODY.replace("**High-Impact**: REQUIRED\n", "").replace(
            "- **High-Impact**: PASS — example\n", "")
        for changes in (dict(body=ordinary), dict(body=BODY.replace(HEAD, "b" * 40)),
                        dict(commit={"oid": "b" * 40}), dict(author={"login": "Author", "__typename": "User"}),
                        dict(body=BODY.replace("**G**: PASS", "**G**: UNVERIFIED"))):
            with self.subTest(changes=changes):
                self.assertEqual(audit.classify(pr(review(state="APPROVED", **changes)))["status"],
                                 "CHECK_EVIDENCE")
        objection = review(author={"login": "second", "__typename": "User"}, state="CHANGES_REQUESTED")
        node = pr(objection, review(state="APPROVED"))
        self.assertEqual(audit.classify(node)["status"], "CHECK_EVIDENCE")
