"""One Norm review question, never a defect finding or a completed opinion."""
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import build_review as review
import review_desk
import review_exchange
import review_impact
import review_inbox
import review_queue


class NormReviewQuestionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = review.collect()
        cls.packet, = [p for p in review_exchange.packets(cls.data) if p["id"] == "361dfe5b9568"]
        cls.card = "docs/review/standing-committee-scope.json"

    def change(self, name, mutate):
        original = review.read
        path = review.ROOT / name
        content = original(path)
        edited = mutate(content)
        self.assertNotEqual(content, edited)
        with patch.object(review, "read", lambda p: edited if p == path else original(p)):
            return review.scope_question(review.ROOT)

    def test_exact_binding(self):
        p = self.packet
        self.assertTrue(review_inbox.public_card(p))
        self.assertNotIn("normBinding", p)
        self.assertEqual(p["group"], "premises")
        self.assertEqual(p["key"], review.question_key(p))
        self.assertFalse(review_impact.roots(review.evidence_material(p)))
        self.assertEqual(p["date"], "2018-03-11")
        self.assertNotIn("status", p)
        for key, value in (("article", 97), ("paragraph", "1"), ("edition", "2004-03-14"),
                           ("quotation", p["quote"][:4]), ("declaration", "other"),
                           ("models", []), ("readingDetail", None), ("conclusion", "altered")):
            def edit(text):
                card = json.loads(text)
                target = card["binding"]
                if key == "conclusion":
                    target = target["readingDetail"]
                target[key] = value
                return json.dumps(card, ensure_ascii=False)
            with self.subTest(field=key):
                self.assertIsNone(self.change(self.card, edit))

    def test_approval_and_sources(self):
        regs = "scripts/norm_verify_registrations.json"
        checks = "data/norm_verify_required_regressions.json"

        def snapshots(text, copies):
            doc = json.loads(text)
            source, = [s for s in doc["sources"] if s["declaration"] == "NormSemanticsPilot.constitution"]
            doc["sources"].remove(source)
            doc["sources"].extend([source] * copies)
            return json.dumps(doc)

        for count in (0, 2):
            self.assertIsNone(self.change(regs, lambda t: snapshots(t, count)))
        self.assertIsNone(self.change(checks, lambda t: json.dumps(
            [x for x in json.loads(t) if not x["function"].endswith(".standingCommitteeScopeReview")])))
        self.assertIsNone(self.change(self.packet["proof"], lambda t: t.replace("县级以上包含县级", "altered")))
        self.assertIsNone(self.change("scripts/norm_verify_witnesses.lean",
                                      lambda t: t.replace("standingPhrases", "otherPhrases")))
        self.assertIsNone(self.change("CnLaw/Generated/Constitution/NormVerify.lean",
                                      lambda t: t.replace("standingCommitteeScopeReview", "missing")))
        self.assertEqual(review.scope_question(review.ROOT)["kind"], self.packet["kind"])

    def test_inactive_guard_or_changed_snapshot_suppresses_card(self):
        path = "CnLaw/Generated/Constitution/NormVerify.lean"
        guard = ("#guard (fun results : List Bool => !results.isEmpty && results.all id)\n"
                 "  (CnLaw.Semantics.Constitution.LocalOrgans.standingCommitteeScopeReview\n"
                 "    CnLaw.Semantics.Constitution.LocalOrgans.standingCommitteeScope\n"
                 "    NormSemanticsPilot.constitution)")
        for original, replacement in (
            (guard, "/-\n" + guard + "\n-/"),
            ("items := CnLawNational.N.Constitution.S001.items", "items := []"),
            ("#guard CnLawNormVerify.snapshotMatchesSource", "-- #guard CnLawNormVerify.snapshotMatchesSource"),
            ("import CnLawNational.S.Constitution.S001", "-- import CnLawNational.S.Constitution.S001"),
        ):
            with self.subTest(original=original):
                self.assertIsNone(self.change(path, lambda t: t.replace(original, replacement, 1)))

    def test_commented_model_or_witness_suppresses_card(self):
        for path in (self.packet["proof"], "scripts/norm_verify_witnesses.lean"):
            with self.subTest(path=path):
                self.assertIsNone(self.change(path, lambda t: "/-\n" + t + "\n-/"))

    def test_relocated_quote_with_updated_manifest_suppresses_card(self):
        corpus = review.ROOT / "corpus/constitution-history"
        path = corpus / "edition-2018.txt"
        index = corpus / "sources.json"
        read = review.read
        lines = read(path).splitlines(keepends=True)
        i = lines.index(self.packet["quote"] + "\n")
        lines[i], lines[i + 1] = lines[i + 1], lines[i]
        changed = "".join(lines)
        sources = read(index).replace(review.digest(read(path)), review.digest(changed))
        self.assertNotEqual(sources, read(index))
        edits = {path: changed, index: sources}
        with patch.object(review, "read", lambda p: edits[p] if p in edits else read(p)):
            self.assertIsNone(review.scope_question(review.ROOT))

    def test_delivery_and_restoration(self):
        from tempfile import TemporaryDirectory
        current = review_impact.snapshot(self.data, "a" * 40)
        rid = self.packet["id"]
        # A stale card is withheld without a manual withdrawal or a ledger edit.
        card = review.ROOT / self.card
        read = review.read
        stale = json.loads(read(card))
        stale["modelDigest"] = "0" * 64
        with patch.object(review, "read", lambda p: json.dumps(stale) if p == card else read(p)):
            absent = review_impact.snapshot(review.collect(), "b" * 40)
        self.assertEqual(review_impact.compare(current, absent)["affected"],
                         {rid: {"material": ["removed"], "paths": []}})
        self.assertEqual(review_impact.compare(absent, current)["affected"],
                         {rid: {"material": ["added"], "paths": []}})
        packets = list(review_exchange.packets(self.data))
        for before, after in ((current, current), (current, absent)):
            _, batch = review_queue.build_bundle(before, after, None, packets)
            self.assertEqual(batch, [])
        manifest, batch = review_queue.build_bundle(absent, current, None, packets)
        self.assertEqual(batch, [self.packet])
        self.assertEqual(manifest["queue"][0]["material"], ["added"])
        self.assertEqual(review_queue.build_bundle(absent, current, None, packets), (manifest, batch))
        self.assertTrue(review_inbox.task_index(manifest, batch))
        with TemporaryDirectory() as tmp:
            directory = Path(tmp) / "bundle"
            review_queue.write_bundle(directory, manifest, batch)
            desk = review_desk.select(self.data, absent, current, directory)
            self.assertEqual([row["id"] for row in desk["pilot"]], [rid])
            with self.assertRaises(ValueError):
                review_desk.select(self.data, current, absent, directory)
        with self.assertRaisesRegex(ValueError, "invalid interval"):
            review_inbox.task_index(dict(manifest, comparison=dict(
                manifest["comparison"], after=current["head"] + "+local")), batch)

    def test_owner_and_snapshot(self):
        def detach(text):
            registry = json.loads(text)
            name = self.packet["proof"].removesuffix(".lean").replace("/", ".")
            for group in registry["groups"]:
                if name in group["imports"]:
                    group["imports"].remove(name)
            return json.dumps(registry)

        self.assertIsNone(self.change("scripts/norm_verify_registrations.json", detach))
        for layer in ("N", "S"):
            self.assertIsNone(self.change(f"CnLawNational/{layer}/Constitution/S001.lean",
                                          lambda t: t + "-- changed\n"))
        self.assertEqual(review.scope_question(review.ROOT)["kind"], self.packet["kind"])
