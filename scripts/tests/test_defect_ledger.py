#!/usr/bin/env python3
"""Unit tests for scripts/build_defect_ledger.py (Unified 2-Bucket Defect Ledger)."""

from __future__ import annotations

import contextlib
import io
import json
import pathlib
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import build_defect_ledger as bdl  # noqa: E402
import national_batch_audit as nba  # noqa: E402


class StaticProofTests(unittest.TestCase):
    def test_semantic_rows_match_original_core_evidence(self):
        # X adds a theorem to A. Y shares it, but its own article points to B.
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            folder = "national_300_semantic_audit"
            reports = root / "reports" / folder
            proofs = root / "results" / folder
            reports.mkdir(parents=True)
            proofs.mkdir(parents=True)
            core = [
                dict(id=key, citation_zh=f"《测试法》第{article}条",
                     lean_file="Core.lean", lean_decl=f"t_{key}", kind="deadlock")
                for key, article in (("a", 10), ("b", 20))
            ]
            semantic = [
                dict(id=key, short_title="测试法", articles=[article], category="deadlock")
                for key, article in (("x", 10), ("y", 20))
            ]
            index = [
                dict(candidate_id=key, proof_status="lean_proved", lean_file="Semantic.lean",
                     theorems=theorems)
                for key, theorems in (("x", ["t_a", "t_shared"]), ("y", ["t_shared"]))
            ]
            (proofs / "proof_index_part_a.json").write_text(json.dumps({"items": index}), encoding="utf-8")
            for cores in (core, core[::-1]):
                (root / "results/faults.json").write_text(json.dumps(cores), encoding="utf-8")
                for rows in (semantic, semantic[::-1]):
                    with self.subTest(first_core=cores[0]["id"], first_semantic=rows[0]["id"]):
                        (reports / "survived_candidates.jsonl").write_text(
                            "".join(json.dumps(row) + "\n" for row in rows), encoding="utf-8"
                        )
                        ledger = bdl.build_ledger(root, include_source_proofs=True)
                        items = {e["primary_id"]: e for e in ledger["items"]}
                        self.assertEqual(set(items), {"a", "b"})
                        for key, source, article in (("a", "x", 10), ("b", "y", 20)):
                            entry = items[key]
                            self.assertEqual(entry["articles"], [article])
                            self.assertEqual({s["id"] for s in entry["source_ids"]}, {key, source})
                            self.assertEqual(set(entry["_source_proofs"]), {key, source})
                            self.assertEqual(entry["lean_theorems"], [f"t_{key}", "t_shared"])

    def test_theorem_block_cache_preserves_doc_changes_and_isolates_results(self):
        source = "/-- First -/ theorem proof : True := trivial\n"
        rows = bdl._extract_theorem_blocks(source)
        self.assertEqual(rows[0][2], "First")
        rows.clear()
        self.assertEqual(bdl._extract_theorem_blocks(source)[0][2], "First")
        self.assertEqual(bdl._extract_theorem_blocks(source.replace("First", "Other"))[0][2], "Other")

    def test_proof_linkage(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = pathlib.Path(tmp.name)
        faults = root / "results/national_310/faults.jsonl"
        lean = root / "CnLaw/Generated/NationalAudit310.lean"
        for path in (faults, lean):
            path.parent.mkdir(parents=True)
        decl = bdl.STATIC_DECLS["punctuation"]
        other = bdl.STATIC_DECLS["danglingRef"]
        good = {"lean_decl": decl}

        def write(*rows):
            faults.write_text("".join(json.dumps(dict(
                id=f"{i:012x}", basis="proved", kind="punctuation",
                citation=f"《示范法》第{i}条",
            ) | row) + "\n" for i, row in enumerate(rows, 1)), encoding="utf-8")

        write({"basis": "mechanical"})
        item, = bdl.build_ledger(root)["items"]
        self.assertFalse(item["has_lean_proof"])
        self.assertEqual(item["lean_theorems"], [])
        namespace = "CnLaw.Generated.NationalAudit310"
        source = (
            f"namespace {namespace}\n"
            'def punctuationWitnesses : List PunctuationWitness := [\n'
            '  ⟨"000000000001", "示范法", 1, 0⟩,\n'
            '  ⟨"000000000002", "示范法", 0, 1⟩\n'
            ']\n'
            + "".join(f"theorem {d.rsplit('.', 1)[1]} : True := True.intro\n" for d in (decl, other))
            + f"end {namespace}\n"
        )
        lean.write_text(source, encoding="utf-8")
        for row in ({}, {"lean_decl": " "}, {"lean_decl": other},
                    good | {"basis": "mechanical"}):
            write(row)
            with self.assertRaisesRegex(ValueError, "000000000001"):
                bdl.build_ledger(root)
        write(good, good)
        with patch.object(bdl.sync_registry, "scan_public_theorems_in_source",
                          wraps=bdl.sync_registry.scan_public_theorems_in_source) as scan:
            items = bdl.build_ledger(root)["items"]
            scan.assert_called_once()
        self.assertEqual(len(items), 2)
        for i in items:
            self.assertTrue(i["has_lean_proof"])
            self.assertEqual(i["lean_theorems"], [decl])
        fallback = root / "CnLawNational/AxiomAudit.lean"
        fallback.parent.mkdir()
        fallback.write_text(source, encoding="utf-8")
        lean.write_text("", encoding="utf-8")
        for _ in range(2):
            with self.assertRaisesRegex(ValueError, "000000000001"):
                bdl.build_ledger(root)
            if lean.exists():
                lean.unlink()

    def test_proof_requires_witness_id_in_matching_list(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            faults = root / "results/national_310/faults.jsonl"
            lean = root / "CnLaw/Generated/NationalAudit310.lean"
            for path in (faults, lean):
                path.parent.mkdir(parents=True)
            certificate = (ROOT / lean.relative_to(root)).read_text(encoding="utf-8")
            lean.write_text(certificate, encoding="utf-8")
            source_rows = [json.loads(line) for line in
                           (ROOT / faults.relative_to(root)).read_text(encoding="utf-8").splitlines()]
            normal = next(r for r in source_rows if r["basis"] == "proved" and r["kind"] == "punctuation")

            def build(row):
                faults.write_text(json.dumps(row) + "\n", encoding="utf-8")
                item, = bdl.build_ledger(root)["items"]
                return item

            self.assertTrue(build(normal)["has_lean_proof"])
            with self.assertRaisesRegex(ValueError, normal["id"]):
                build(dict(normal, id=f" {normal['id']} "))
            for fid, kind, citation in (
                ("aabbccddeeff", "danglingRef", "《示范法》第三条援引第二条第四款"),
                ("bbccddeeff00", "designationGap", "《示范法》起始条号（第三条）"),
                (normal["id"], "danglingRef", "《示范法》第三条援引第二条第四款"),
            ):
                with self.subTest(id=fid, kind=kind), self.assertRaisesRegex(ValueError, fid):
                    build(dict(normal, id=fid, kind=kind, citation=citation, lean_decl=bdl.STATIC_DECLS[kind]))

            # A same-named list in a nested namespace can compile without
            # contributing to the theorem over the canonical witness list.
            fid = "aabbccddeeff"
            header = "def danglingOutOfRangeWitnesses : List DanglingArticleWitness := ["
            shadow = f'namespace Other\n{header}\n  ⟨"{fid}", "示例法", "示例法", 99, 1⟩\n]\nend Other\n'
            lean.write_text(certificate.replace(header, shadow + header), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, fid):
                build(dict(normal, id=fid, kind="danglingRef", lean_decl=bdl.STATIC_DECLS["danglingRef"]))

            # The ID appears in the source but the comment removes it from the proof.
            fid = normal["id"]
            uncommented = next(line for line in certificate.splitlines() if f'⟨"{fid}",' in line)
            lean.write_text(certificate.replace(uncommented, f"/-\n{uncommented}\n-/"), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, fid):
                build(normal)

    def test_export_rejects_uncovered_proved_rows_before_writing(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            lean = root / nba.STATIC_CERTIFICATE
            lean.parent.mkdir(parents=True)
            lean.write_bytes((ROOT / nba.STATIC_CERTIFICATE).read_bytes())
            with patch.object(nba, "ROOT", root):
                for kind, proof_type in (("danglingRef", "dangling_para"), ("designationGap", "start_gap")):
                    fid = nba.stable_fault_id(proof_type)
                    row = {"id": fid, "kind": kind, "basis": "proved", "proof_meta": {"type": proof_type}}
                    with self.subTest(kind=kind), self.assertRaisesRegex(ValueError, fid):
                        nba.write_exports([], [row], {}, [], {})
            self.assertFalse((root / "results").exists())


class UnifiedDefectLedgerTests(unittest.TestCase):
    def test_conflict_theorem_attribute_layout_preserves_candidate(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            module = root / "CnLaw/Semantics/Economic/DemoLaw.lean"
            module.parent.mkdir(parents=True)
            name = "art12_penalty_inversion_witness"
            for separator in ("\n", " ", ""):
                with self.subTest(separator=separator):
                    module.write_text(
                        f"namespace Demo\n@[simp]{separator}theorem {name} : True := True.intro\nend Demo\n",
                        encoding="utf-8",
                    )
                    rows = bdl.scan_deep_semantics_conflicts(root)
                    self.assertEqual([row["lean_theorems"] for row in rows], [[f"Demo.{name}"]])

    def test_conflict_theorem_documents_follow_public_declaration_positions(self):
        prefix = 'def continued : String := "before' + "\\" + '\n    after"\n'
        source = prefix + """namespace One
/-! 第一节 -/ /-- 第一项核心缺陷定理。 -/ @[simp] theorem penalty_inversion_witness : True := True.intro
/-- 私有观察，不作为立法缺陷入库。 -/
@[simp] private theorem hidden_penalty_inversion : True := True.intro
theorem afterPrivate : True := True.intro
/-- 实现文档，旧规则会误挂在下一条定理上。 -/
@[simp] def markedDef : Bool := true
theorem afterDef : True := True.intro
/-
/-- 仅位于注释内的文档。 -/
@[simp] theorem commented_penalty_inversion : True := True.intro
-/ @[simp] theorem afterComment : True := True.intro
def commentInString := "hello
/- hello"
/-- 多行字符串后的缺陷定理。 -/
@[simp] theorem afterString_penalty_inversion : True := True.intro
end One
namespace Two
/-! 第二节 -/
/-- 第二项核心缺陷定理。 -/
@[simp]
theorem
penalty_inversion_witness : True := True.intro
end Two
"""
        self.assertEqual(
            bdl._extract_theorem_blocks(source),
            [
                ("One.penalty_inversion_witness", "penalty_inversion_witness", "第一项核心缺陷定理。", "第一节"),
                ("One.afterPrivate", "afterPrivate", "", "第一节"),
                ("One.afterDef", "afterDef", "", "第一节"),
                ("One.afterComment", "afterComment", "", "第一节"),
                ("One.afterString_penalty_inversion", "afterString_penalty_inversion", "多行字符串后的缺陷定理。", "第一节"),
                ("Two.penalty_inversion_witness", "penalty_inversion_witness", "第二项核心缺陷定理。", "第二节"),
            ],
        )

    def test_trailing_block_comment_does_not_supply_theorem_docstring(self):
        prefix = (
            "namespace Demo\n"
            "def unrelated : Nat := 0 /-\n"
            "/-- 不作为立法缺陷入库。 -/\n"
            "-/"
        )
        suffix = "\n@[simp] theorem art12_penalty_inversion_witness : True := True.intro\nend Demo\n"
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            module = root / "CnLaw/Semantics/Economic/DemoLaw.lean"
            module.parent.mkdir(parents=True)
            for trailing, doc in (("", ""), (" /-- 真实说明。 -/", "真实说明。")):
                with self.subTest(trailing=trailing):
                    source = prefix + trailing + suffix
                    module.write_text(source, encoding="utf-8")
                    self.assertEqual(
                        bdl._extract_theorem_blocks(source),
                        [("Demo.art12_penalty_inversion_witness", "art12_penalty_inversion_witness", doc, "")],
                    )
                    rows = bdl.scan_deep_semantics_conflicts(root)
                    self.assertEqual([row["lean_theorems"] for row in rows], [["Demo.art12_penalty_inversion_witness"]])
                    if doc:
                        self.assertEqual(rows[0]["summary_zh"], doc)

    @classmethod
    def setUpClass(cls) -> None:
        cls.ledger = bdl.build_ledger(ROOT)
        cls.summary = cls.ledger["summary"]
        cls.items = cls.ledger["items"]

    def test_determinism_and_committed_file_sync(self) -> None:
        rendered_1 = bdl.render_ledger_json(ROOT)
        rendered_2 = bdl.render_ledger_json(ROOT)
        self.assertEqual(rendered_1, rendered_2)
        self.assertNotIn("\r\n", rendered_1, "CRLF forbidden in rendered ledger")

        # Topic PRs may add new deep_semantics_exposed findings without editing the global
        # ledger hotspot; post-merge sync-status.yml refreshes results/unified_defects_ledger.json
        # and runs strict `build_defect_ledger.py --check`.
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(bdl.main(["--check-topic"]), 0)

        committed = ROOT / bdl.LEDGER_OUTPUT_REL
        self.assertTrue(committed.is_file(), f"Missing {bdl.LEDGER_OUTPUT_REL}")
        raw = committed.read_bytes()
        self.assertFalse(raw.startswith(b"\xef\xbb\xbf"), "UTF-8 BOM forbidden")
        self.assertNotIn(b"\r\n", raw, "CRLF forbidden")
        committed_doc = json.loads(raw.decode("utf-8"))
        self.assertEqual(committed_doc.get("schema_version"), bdl.SCHEMA_VERSION)
        cs = committed_doc["summary"]
        self.assertEqual(
            cs["confirmed_total"] + cs["candidate_to_review_total"],
            cs["total_deduplicated"],
        )
        self.assertEqual(len(committed_doc["items"]), cs["total_deduplicated"])

    def test_input_order_does_not_change_proof_attribution(self) -> None:
        source = ROOT / "results/faults.json"
        read = pathlib.Path.read_text
        rows = json.loads(read(source, encoding="utf-8"))

        def build(ordered_rows: list[dict]) -> dict:
            def read_input(path: pathlib.Path, *args, **kwargs):
                if path == source:
                    return json.dumps(ordered_rows, ensure_ascii=False)
                return read(path, *args, **kwargs)

            with patch.object(pathlib.Path, "read_text", read_input):
                return bdl.build_ledger(ROOT)

        forward = build(rows)
        backward = build(list(reversed(rows)))
        self.assertEqual(forward, backward)
        by_id = {e["primary_id"]: e for e in forward["items"]}
        labor = "CnLaw.Semantics.LaborContract."
        self.assertEqual(by_id["54190c21107c"]["lean_theorems"], [labor + "art14_interpretation_divergence"])
        self.assertEqual(by_id["a2b8cfda4ff2"]["lean_theorems"], [labor + "probation_cliff_at_36_months"])
        self.assertEqual(
            by_id["abea91320860"]["lean_theorems"],
            [labor + name for name in (
                "severance_cliff_concrete_20y", "severance_non_monotone_cliff",
                "severance_patched_monotone_wage",
            )],
        )
        # The header alone cannot promote a notice-pay comparison to an article finding.
        notice = next(e for e in forward["items"] if labor + "notice_pay_base_divergence" in e["lean_theorems"])
        self.assertEqual(notice["review_bucket"], "candidate_to_review")
        self.assertEqual(notice["articles"], [])
        self.assertEqual(notice["lean_theorems"], [labor + "notice_pay_base_divergence"])

    def test_strict_check_mode_and_topic_isolation_in_sandbox(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            ledger_path = sandbox / bdl.LEDGER_OUTPUT_REL
            base_sha = "a" * 40

            with patch.object(bdl, "ROOT", sandbox):
                # Missing ledger fails closed in both strict and topic modes.
                with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                    self.assertEqual(bdl.main(["--check"]), 1)
                    self.assertEqual(bdl.main(["--check-topic"]), 1)

                # Initial central sync writes a clean UTF-8/LF ledger passing strict --check.
                with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                    self.assertEqual(bdl.main([]), 0)
                raw = ledger_path.read_bytes()
                self.assertFalse(raw.startswith(b"\xef\xbb\xbf"), "UTF-8 BOM forbidden")
                self.assertNotIn(b"\r\n", raw, "CRLF forbidden")
                base_ledger_text = raw.decode("utf-8")
                with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                    self.assertEqual(bdl.main(["--check"]), 0)
                    self.assertEqual(bdl.main(["--check-topic"]), 0)

                # Simulate a topic PR exposing a new conflict while leaving the global ledger untouched.
                mod = sandbox / "CnLaw" / "Semantics" / "Economic" / "TopicConflictDemo.lean"
                mod.parent.mkdir(parents=True)
                mod.write_text(
                    "/-!\n# 《示范专题法》第88条边界证明\n-/\n"
                    "namespace CnLaw.Semantics.Economic.TopicConflictDemo\n"
                    "/-- 核心缺陷定理：第 88 条临界点罚款上限倒挂。 -/\n"
                    "theorem art88_penalty_inversion_witness : True := True.intro\n"
                    "end CnLaw.Semantics.Economic.TopicConflictDemo\n",
                    encoding="utf-8",
                    newline="\n",
                )

                # Strict --check (used by sync-status.yml) must still reject out-of-sync committed files.
                err = io.StringIO()
                with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(err):
                    self.assertEqual(bdl.main(["--check"]), 1)
                self.assertIn("OUT OF SYNC", err.getvalue())

                # Topic isolation must accept the untouched base ledger without hotspot edits.
                with patch.object(bdl, "read_base_file", return_value=base_ledger_text):
                    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                        self.assertEqual(bdl.main(["--check-topic"]), 0)
                        self.assertEqual(bdl.check_topic_ledger(sandbox, base=base_sha), 0)

                    # Hand-edited partial drift (neither base nor full fresh output) must fail closed.
                    ledger_path.write_text('{"schema_version":"stale"}\n', encoding="utf-8", newline="\n")
                    partial_err = io.StringIO()
                    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(partial_err):
                        self.assertEqual(bdl.check_topic_ledger(sandbox, base=base_sha), 1)
                    self.assertIn("Restore base", partial_err.getvalue())

                    # Full regeneration (e.g. central sync commit) passes both strict and topic modes.
                    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                        self.assertEqual(bdl.main([]), 0)
                        self.assertEqual(bdl.main(["--check"]), 0)
                        self.assertEqual(bdl.check_topic_ledger(sandbox, base=base_sha), 0)

    def test_two_bucket_partition_and_confirmed_taxonomy(self) -> None:
        s = self.summary
        resolved_fp = [e for e in self.items if e["review_bucket"] == "resolved_false_positive"]
        expected_buckets = {"confirmed", "candidate_to_review"} | ({"resolved_false_positive"} if resolved_fp else set())
        self.assertEqual(set(self.ledger["buckets"].keys()), expected_buckets)
        for item in self.items:
            self.assertIn(item["review_bucket"], expected_buckets)

        confirmed = [e for e in self.items if e["review_bucket"] == "confirmed"]
        candidates = [e for e in self.items if e["review_bucket"] == "candidate_to_review"]
        self.assertEqual(len(confirmed), s["confirmed_total"])
        self.assertEqual(len(resolved_fp), int(s.get("resolved_false_positive_total", 0)))
        self.assertEqual(len(candidates), s["candidate_to_review_total"])
        self.assertEqual(len(confirmed) + len(resolved_fp) + len(candidates), s["total_deduplicated"])
        self.assertEqual(len(self.items), s["total_deduplicated"])

        # Core Channel 1 confirmed subset must match results/summary.json; additional confirmed items
        # may come from verified human decision events in review_events.jsonl.
        core_summary = json.loads((ROOT / "results" / "summary.json").read_text(encoding="utf-8"))
        core_confirmed = [
            e for e in confirmed
            if "core_deep_audit" in e["source_channels"] and not e.get("adjudication")
        ]
        self.assertEqual(len(core_confirmed), int(core_summary["total_faults"]))
        core_tax = {
            k: sum(1 for e in core_confirmed if e.get("taxonomy") == k)
            for k in ("legislativeDefect", "interpretiveGap", "constructiveLeave")
        }
        self.assertEqual(core_tax, core_summary["by_taxonomy"])
        self.assertGreaterEqual(s["confirmed_total"], int(core_summary["total_faults"]))
        self.assertEqual(sum(s["confirmed_by_taxonomy"].values()), s["confirmed_total"])

        # Proof counts partition cleanly
        cand_lean = sum(1 for e in candidates if e["has_lean_proof"])
        self.assertEqual(cand_lean, s["candidate_with_lean_proof"])
        self.assertEqual(
            s["candidate_with_lean_proof"] + s["candidate_doctrinal_only"],
            s["candidate_to_review_total"],
        )
        self.assertEqual(
            sum(1 for e in self.items if e["has_lean_proof"]),
            s["total_with_lean_proof"],
        )

    def test_zero_double_counting_and_complete_source_accounting(self) -> None:
        ids = [e["id"] for e in self.items]
        self.assertEqual(len(ids), len(set(ids)), "Duplicate ledger entry IDs found")

        seen_channel_ids: set[tuple[str, str]] = set()
        counts_by_ch: dict[str, int] = {ch: 0 for ch in bdl.CHANNEL_ORDER}
        for e in self.items:
            self.assertTrue(e["source_channels"])
            self.assertTrue(e["source_ids"])
            for sid in e["source_ids"]:
                pair = (sid["channel"], sid["id"])
                self.assertNotIn(pair, seen_channel_ids, f"Double-counted source record: {pair}")
                seen_channel_ids.add(pair)
                counts_by_ch[sid["channel"]] += 1

        # Every raw record across all 7 channels is accounted for exactly once
        self.assertEqual(counts_by_ch, self.summary["raw_channel_counts"])
        self.assertEqual(sum(counts_by_ch.values()), self.summary["raw_total_before_dedup"])
        self.assertEqual(
            self.summary["raw_total_before_dedup"] - self.summary["deduplicated_merged_count"],
            self.summary["total_deduplicated"],
        )

    def test_part_a_b_and_z3_exact_proof_linkage(self) -> None:
        s = self.summary
        self.assertEqual(s["raw_channel_counts"]["national_semantic_300"], 393)
        self.assertEqual(s["semantic_300_proved_raw"], 305)
        self.assertEqual(s["semantic_300_doctrinal_only_raw"], 88)
        self.assertEqual(s["raw_channel_counts"]["national_z3_300"], 36)
        self.assertEqual(s["z3_300_proved_raw"], 36)
        self.assertEqual(s["raw_channel_counts"]["national_static_300"], 137)
        self.assertEqual(s["raw_channel_counts"]["core_deep_audit"], 22)
        self.assertEqual(s["raw_channel_counts"]["admin_regs_z3"], 95)
        self.assertEqual(s["admin_regs_z3_proved_raw"], 95)
        self.assertEqual(s["raw_channel_counts"]["ji_static_audit"], 80)
        self.assertEqual(s["ji_static_proved_raw"], 71)
        self.assertEqual(s["ji_static_mechanical_raw"], 9)

        # Every Z3 finding (national 300 & 584 admin regs) in the ledger must carry a verified Lean proof
        for e in self.items:
            if "national_z3_300" in e["source_channels"] or "admin_regs_z3" in e["source_channels"]:
                self.assertTrue(e["has_lean_proof"], f"Z3 item missing Lean proof: {e['id']}")
                self.assertTrue(e["lean_file"], f"Z3 item missing lean_file: {e['id']}")
                self.assertTrue(e["lean_theorems"], f"Z3 item missing lean_theorems: {e['id']}")
            if "admin_regs_z3" in e["source_channels"]:
                self.assertEqual(e["review_bucket"], "candidate_to_review")
                self.assertIn("CnLaw/Findings/AdminRegsZ3Discoveries.lean", e["lean_files"])
            if "ji_static_audit" in e["source_channels"]:
                self.assertEqual(e["review_bucket"], "candidate_to_review")
                if e["has_lean_proof"]:
                    self.assertIn("CnLaw/Generated/JudicialInterpAudit.lean", e["lean_files"])

        ji_items = [e for e in self.items if "ji_static_audit" in e["source_channels"]]
        self.assertEqual(sum(1 for e in ji_items if e["has_lean_proof"]), 71)
        self.assertEqual(sum(1 for e in ji_items if not e["has_lean_proof"]), 9)

    def test_human_readable_counterexamples_and_channel_labels(self) -> None:
        for ch_meta in self.ledger["channels"].values():
            self.assertNotIn("扫雷", ch_meta["zh"])
        for e in self.items:
            for field in ("title_zh", "summary_zh", "counterexample_zh"):
                text = str(e.get(field) or "")
                self.assertFalse(
                    '{"' in text or "Z3 边界见证：{" in text,
                    f"Raw JSON leaked into human-facing {field} for {e['id']}: {text[:120]}",
                )
            if e["source_channels"] == ["national_z3_300"] or e["source_channels"] == ["admin_regs_z3"]:
                self.assertTrue(
                    str(e.get("counterexample_zh") or "").startswith("反例情景："),
                    f"Z3-only item missing Chinese counterexample: {e['id']}",
                )

        # Unit checks for fractional percentages and statutory rank wording
        self.assertEqual(bdl._fmt_unit_value("1/8", "pct"), "12.5%")
        self.assertEqual(bdl._fmt_unit_value("1/2", "pct"), "50%")
        self.assertEqual(bdl._fmt_unit_value("3/200", "pct"), "1.5%")

        same_rank = bdl._format_z3_witness_zh(
            {
                "admin_reconsideration_law_days": 60,
                "special_law_days": 15,
                "min_conflict_day": 16,
                "max_conflict_day": 60,
                "conflict_window_days": 45,
            }
        )
        self.assertIn("《行政复议法》仍允许受理", same_rank)
        self.assertNotIn("上位法", same_rank)

        lower_reg = bdl._format_z3_witness_zh(
            {
                "admin_reconsideration_law_days": 60,
                "special_reg_days": 15,
                "min_conflict_day": 16,
                "max_conflict_day": 60,
                "conflict_window_days": 45,
                "norm_level": "adminRegulation",
            }
        )
        self.assertIn("上位法仍允许受理", lower_reg)

        # Verify all 10 live Z3 witness schemas format cleanly without raw JSON or double-percent
        for rel in ("results/national_300_z3/z3_findings.json", "results/admin_regs_z3/z3_findings.json"):
            doc = json.loads((ROOT / rel).read_text(encoding="utf-8"))
            for row in doc.get("findings", []):
                w = bdl._parse_z3_witness(row.get("z3_witness"))
                self.assertIsInstance(w, dict, f"Expected parsed witness dict for {row.get('id')}")
                rendered = bdl._format_z3_witness_zh(w, str(row.get("kind", "")))
                self.assertTrue(rendered.startswith("反例情景："))
                self.assertNotIn("%%", rendered)
                self.assertNotIn('{"', rendered)

    def test_channels_6_and_7_fail_closed_on_unverified_theorem(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            lean_dir = sandbox / "CnLaw" / "Findings"
            lean_dir.mkdir(parents=True)
            (lean_dir / "AdminRegsZ3Discoveries.lean").write_text(
                "namespace CnLaw.Findings.AdminRegsZ3Discoveries\n"
                "theorem real_thm : True := True.intro\n"
                "end CnLaw.Findings.AdminRegsZ3Discoveries\n",
                encoding="utf-8",
                newline="\n",
            )
            az_dir = sandbox / "results" / "admin_regs_z3"
            az_dir.mkdir(parents=True)
            (az_dir / "z3_findings.json").write_text(
                json.dumps(
                    {
                        "findings": [
                            {
                                "id": "bad000000001",
                                "basis": "proved",
                                "kind": "penalty-inversion",
                                "domain": "市场秩序与价格监管",
                                "reg_short_title": "示范条例",
                                "citation_zh": "《示范条例》第1条",
                                "explanation_zh": "测试未验证定理拒收。",
                                "lean_file": "CnLaw/Findings/AdminRegsZ3Discoveries.lean",
                                "lean_decl": "CnLaw.Findings.AdminRegsZ3Discoveries.nonexistent_thm",
                            }
                        ]
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
                newline="\n",
            )
            with self.assertRaises(ValueError):
                bdl.build_ledger(sandbox)

        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            lean_dir = sandbox / "CnLaw" / "Generated"
            lean_dir.mkdir(parents=True)
            (lean_dir / "JudicialInterpAudit.lean").write_text(
                "namespace CnLaw.Generated.JudicialInterpAudit\n"
                "theorem real_cert : True := True.intro\n"
                "end CnLaw.Generated.JudicialInterpAudit\n",
                encoding="utf-8",
                newline="\n",
            )
            ji_dir = sandbox / "results" / "ji_static_audit"
            ji_dir.mkdir(parents=True)
            (ji_dir / "faults.jsonl").write_text(
                json.dumps(
                    {
                        "id": "badji0000001",
                        "basis": "proved",
                        "kind": "danglingRef",
                        "citation": "《示范司法解释》第1条",
                        "explanation": "测试司法解释未验证定理拒收。",
                        "lean_decl": "CnLaw.Generated.JudicialInterpAudit.nonexistent_cert",
                    },
                    ensure_ascii=False,
                )
                + "\n",
                encoding="utf-8",
                newline="\n",
            )
            with self.assertRaises(ValueError):
                bdl.build_ledger(sandbox)

    def test_schema_integrity_departments_and_links(self) -> None:
        valid_depts = set(bdl.DEPARTMENT_ORDER)
        for e in self.items:
            self.assertIn(e["department"], valid_depts)
            self.assertTrue(e["citation_zh"])
            self.assertTrue(e["title_zh"])
            self.assertTrue(e["summary_zh"])
            self.assertTrue(e["review_url"].startswith("https://github.com/lean-cn-law/lean-cn-law/issues"))
            self.assertTrue(e["department_issue_url"].startswith("https://github.com/lean-cn-law/lean-cn-law/issues/44"))
            self.assertIn("template=legal_review.yml", e["review_form_url"])

            if e["has_lean_proof"]:
                self.assertTrue(e["lean_file"])
                self.assertTrue(e["lean_theorems"])
                self.assertTrue(e["lean_file_url"].startswith(bdl.GITHUB_BLOB + "/"))
                for lf in e["lean_files"]:
                    self.assertTrue((ROOT / lf).is_file(), f"Nonexistent lean_file {lf} on {e['id']}")
            else:
                self.assertEqual(e["lean_file"], "")
                self.assertEqual(e["lean_theorems"], [])
                self.assertEqual(e["lean_file_url"], "")

        # Department rollup matches global totals
        self.assertEqual(sum(d["total"] for d in self.ledger["by_department"]), self.summary["total_deduplicated"])
        self.assertEqual(sum(d["confirmed"] for d in self.ledger["by_department"]), self.summary["confirmed_total"])
        self.assertEqual(
            sum(d["candidate_to_review"] for d in self.ledger["by_department"]),
            self.summary["candidate_to_review_total"],
        )

    def test_deep_semantics_exposed_scanner_surfaces_real_conflicts_and_filters_positive_rules(self) -> None:
        # Live repo must surface real exposed deep-semantics conflicts
        self.assertGreaterEqual(self.summary["deep_semantics_exposed_new_unique"], 8)
        deep_files = {
            e["lean_file"]
            for e in self.items
            if "deep_semantics_exposed" in e["source_channels"]
        }
        for expected in (
            "CnLaw/Semantics/CivilCommercial/Property/MovableSecurityPriority.lean",
            "CnLaw/Semantics/CivilCommercial/Company/LegalLiabilityPenalties.lean",
            "CnLaw/Semantics/Criminal/Sentencing/SentenceMerge.lean",
            "CnLaw/Semantics/CivilCommercial/Company/BoardRecusal.lean",
        ):
            self.assertIn(expected, deep_files, f"Expected deep semantics conflict file missing: {expected}")

        # Positive ordinary rule modules must NOT be flagged as false positives
        for clean_file in (
            "CnLaw/Semantics/Economic/Taxation/VatInputTransfer.lean",
            "CnLaw/Semantics/Procedural/CivilProcedure/AuctionDefault.lean",
            "CnLaw/Semantics/Social/WorkInjury/IllegalEmploymentCompensation.lean",
            "CnLaw/Semantics/CivilCommercial/Property/OwnersVoting.lean",
        ):
            self.assertNotIn(clean_file, deep_files, f"False positive flagged in {clean_file}")

        # Synthetic scanner isolation test
        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            mod = sandbox / "CnLaw" / "Semantics" / "Economic" / "DemoLaw.lean"
            mod.parent.mkdir(parents=True)
            mod.write_text(
                """/-!
# 《示范经济法》第12条数值边界与冲突证明
-/
namespace CnLaw.Semantics.DemoLaw

/-- 守恒定理：修法补丁消除罚则倒挂。 -/
theorem art12_patched_monotone : True := True.intro

/-- 排期观察（不作为 legislativeDefect 入库）。 -/
theorem art12_scheduling_note : True := True.intro

/-- 核心缺陷定理：第 12 条 10 万元临界点处罚款上限倒挂。 -/
theorem art12_penalty_inversion_witness : True := True.intro

/-- 正面单调性：无冲突。 -/
theorem art12_no_conflict : True := True.intro

end CnLaw.Semantics.DemoLaw
""",
                encoding="utf-8",
                newline="\n",
            )
            found = bdl.scan_deep_semantics_conflicts(sandbox)
            self.assertEqual(len(found), 1)
            self.assertEqual(found[0]["law"], "示范经济法")
            self.assertEqual(found[0]["articles"], [12])
            self.assertEqual(found[0]["department"], "经济法")
            self.assertEqual(
                found[0]["lean_theorems"],
                ["CnLaw.Semantics.DemoLaw.art12_penalty_inversion_witness"],
            )

    def test_deep_semantics_scanner_quote_must_be_verbatim_official_and_enums_cleaned(self) -> None:
        from unittest import mock

        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            mod = sandbox / "CnLaw" / "Semantics" / "Economic" / "DemoLaw.lean"
            mod.parent.mkdir(parents=True)
            mod.write_text(
                """/-!
# 《示范经济法》第12条数值边界与冲突证明（引号片段：“10% 与 51 人取大值之严格参考口径”）
-/
namespace CnLaw.Semantics.DemoLaw

/-- 核心缺陷定理（第 12 条罚则倒挂，legislativeDefect）：引文“五万元以上的，处五万元以上罚款”与上限冲突。 -/
theorem art12_penalty_inversion_demo : True := True.intro

end CnLaw.Semantics.DemoLaw
""",
                encoding="utf-8",
                newline="\n",
            )
            with mock.patch.object(
                bdl,
                "extract_verified_article_texts",
                return_value={"full_texts": ["违法所得五万元以上的，处五万元以上罚款。"], "norm_quotes_by_article": {}},
            ):
                found = bdl.scan_deep_semantics_conflicts(sandbox)
            self.assertEqual(len(found), 1)
            # Header pseudo-quote is not in official text; theorem doc quote is verbatim.
            self.assertEqual(found[0]["quote"], "五万元以上的，处五万元以上罚款")
            self.assertNotIn("legislativeDefect", found[0]["title_zh"])
            self.assertNotIn("legislativeDefect", found[0]["summary_zh"])

            # When official text lookup fails, quote must fail closed to "" and source_id stays unchanged.
            with mock.patch.object(
                bdl, "extract_verified_article_texts", side_effect=FileNotFoundError("no corpus")
            ):
                found_empty = bdl.scan_deep_semantics_conflicts(sandbox)
            self.assertEqual(len(found_empty), 1)
            self.assertEqual(found_empty[0]["quote"], "")
            self.assertEqual(found[0]["source_id"], found_empty[0]["source_id"])

    def test_clean_unreviewed_enum_codes_tidy_punctuation(self) -> None:
        self.assertEqual(
            bdl._clean_unreviewed_enum_codes("（第 250 条上限充要条件，legislativeDefect）： 内容"),
            "（第 250 条上限充要条件）： 内容",
        )
        self.assertEqual(
            bdl._clean_unreviewed_enum_codes("（待法学复核，interpretiveGap 线索，非夸大）： 内容"),
            "（待法学复核，非夸大）： 内容",
        )
        self.assertEqual(
            bdl._clean_unreviewed_enum_codes("说明（interpretiveGap）结束"),
            "说明结束",
        )
        self.assertEqual(
            bdl._clean_unreviewed_enum_codes("说明（legislativeDefect，详见下文）"),
            "说明（详见下文）",
        )
        self.assertEqual(
            bdl._clean_unreviewed_enum_codes("说明（interpretiveGap 候选）"),
            "说明",
        )
        self.assertEqual(
            bdl._clean_unreviewed_enum_codes("说明 (falsePositive) 结束"),
            "说明 结束",
        )
        self.assertEqual(
            bdl._clean_unreviewed_enum_codes("foo_legislativeDefect_bar"),
            "foo_legislativeDefect_bar",
        )

    def test_deep_semantics_quote_rejects_cross_article_splice_empty_law_and_too_short(self) -> None:
        from unittest import mock

        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            statutes = {
                "cn_05_900": {
                    "law_id": "cn_05_900",
                    "short_title": "示范商法",
                    "title_zh": "中华人民共和国示范商法",
                }
            }
            with mock.patch.object(
                bdl,
                "extract_verified_article_texts",
                return_value={
                    "full_texts": [
                        "第十条内容以甲条原文结尾。",
                        "乙条原文开头属于第十一条。",
                    ],
                    "norm_quotes_by_article": {},
                },
            ) as mocked_extract:
                official_cache: dict[tuple[str, tuple[int, ...]], tuple[str, ...]] = {}
                # Cross-article splice must be rejected; single-article verbatim substring succeeds.
                self.assertEqual(
                    bdl._verified_deep_semantics_quote(
                        sandbox,
                        "示范商法",
                        [10, 11],
                        ["甲条原文结尾。乙条原文开头"],
                        statutes_cache=statutes,
                        parsed_corpus_cache={},
                        official_cache=official_cache,
                    ),
                    "",
                )
                self.assertEqual(
                    bdl._verified_deep_semantics_quote(
                        sandbox,
                        "示范商法",
                        [10, 11],
                        ["甲条原文结尾。乙条原文开头", "甲条原文结尾。"],
                        statutes_cache=statutes,
                        parsed_corpus_cache={},
                        official_cache=official_cache,
                    ),
                    "甲条原文结尾。",
                )
                # Candidates shorter than min stripped length (6 chars) must be rejected.
                self.assertEqual(
                    bdl._verified_deep_semantics_quote(
                        sandbox,
                        "示范商法",
                        [10, 11],
                        ["   原 文   "],
                        statutes_cache=statutes,
                        parsed_corpus_cache={},
                        official_cache=official_cache,
                    ),
                    "",
                )
                # Empty law name (or only guillemets) must fail closed without calling extractor.
                calls_before = mocked_extract.call_count
                for empty_law in ("", "   ", "《》"):
                    self.assertEqual(
                        bdl._verified_deep_semantics_quote(
                            sandbox,
                            empty_law,
                            [10],
                            ["甲条原文结尾。"],
                            statutes_cache=statutes,
                            parsed_corpus_cache={},
                            official_cache={},
                        ),
                        "",
                    )
                self.assertEqual(mocked_extract.call_count, calls_before)

    def test_national_corpus_source_json_per_article_dir_and_single_md_end_to_end(self) -> None:
        import hashlib
        from corpus_checksums import article_directory_digest

        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            # 1) per_article_dir using relative "file": "articles" and "directory_sha256" fallback
            art33_text = "# 第三十三条\n\n出口经营者未取得许可出口管制物项的，由国家出口管制管理部门责令停止违法行为，没收违法所得。\n"
            art33_bytes = art33_text.encode("utf-8")
            art33_sha = hashlib.sha256(art33_bytes).hexdigest()
            dir_pins = {"第033条.md": art33_sha}
            dir_sha = article_directory_digest(dir_pins)
            art33_path = sandbox / "corpus" / "national" / "cn_05_901" / "articles" / "第033条.md"
            art33_path.parent.mkdir(parents=True, exist_ok=True)
            art33_path.write_bytes(art33_bytes)
            (sandbox / "corpus" / "national" / "cn_05_901" / "source.json").write_text(
                json.dumps(
                    [
                        {
                            "law_id": "cn_05_901",
                            "file": "articles",
                            "format": "per_article_dir",
                            "files_sha256": dir_pins,
                            "directory_sha256": dir_sha,
                        }
                    ],
                    ensure_ascii=False,
                ),
                encoding="utf-8",
                newline="\n",
            )

            # 2) single_md using relative "file": "cn_04_902.md" and "body_sha256" fallback
            single_text = "# 示范单文件法\n\n第二条　行政机关实施检查时，应当由两名以上执法人员出示执法证件。\n"
            single_bytes = single_text.encode("utf-8")
            single_sha = hashlib.sha256(single_bytes).hexdigest()
            single_path = sandbox / "corpus" / "national" / "cn_04_902" / "cn_04_902.md"
            single_path.parent.mkdir(parents=True, exist_ok=True)
            single_path.write_bytes(single_bytes)
            (sandbox / "corpus" / "national" / "cn_04_902" / "source.json").write_text(
                json.dumps(
                    {
                        "law_id": "cn_04_902",
                        "file": "cn_04_902.md",
                        "format": "single_md",
                        "body_sha256": single_sha,
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
                newline="\n",
            )

            # 3) single_md unnumbered_decision using "parser": "unnumbered_decision" and "body_sha256"
            unnum_text = "# 示范决定\n\n<!-- INFO END -->\n# 示范决定\n\n为了便于实施相关法律，特作如下决定。\n"
            unnum_bytes = unnum_text.encode("utf-8")
            unnum_sha = hashlib.sha256(unnum_bytes).hexdigest()
            unnum_path = sandbox / "corpus" / "national" / "cn_02_903" / "cn_02_903.md"
            unnum_path.parent.mkdir(parents=True, exist_ok=True)
            unnum_path.write_bytes(unnum_bytes)
            (sandbox / "corpus" / "national" / "cn_02_903" / "source.json").write_text(
                json.dumps(
                    [
                        {
                            "law_id": "cn_02_903",
                            "file": "cn_02_903.md",
                            "format": "single_md",
                            "parser": "unnumbered_decision",
                            "body_sha256": unnum_sha,
                        }
                    ],
                    ensure_ascii=False,
                ),
                encoding="utf-8",
                newline="\n",
            )

            # 4) traversal escape outside corpus/ must raise ValueError (never swallowed)
            (sandbox / "outside.md").write_text("# 第一条\n\n外部越界文本。\n", encoding="utf-8", newline="\n")
            esc_dir = sandbox / "corpus" / "national" / "cn_04_904"
            esc_dir.mkdir(parents=True, exist_ok=True)
            (esc_dir / "source.json").write_text(
                json.dumps(
                    {
                        "law_id": "cn_04_904",
                        "file": "../../../outside.md",
                        "format": "single_md",
                        "body_sha256": hashlib.sha256(b"# \xe7\xac\xac\xe4\xb8\x80\xe6\x9d\xa1\n\n\xe5\xa4\x96\xe9\x83\xa8\xe8\xb6\x8a\xe7\x95\x8c\xe6\x96\x87\xe6\x9c\xac\xe3\x80\x82\n").hexdigest(),
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
                newline="\n",
            )

            # Write national_300_skeleton_index.json
            (sandbox / "reports").mkdir(parents=True, exist_ok=True)
            (sandbox / "reports" / "national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "totals": {"live_statutes": 4},
                        "statutes": [
                            {
                                "law_id": "cn_05_901",
                                "module": "CnLawNational.S.Economic.S901",
                                "short_title": "示范出口法",
                                "title_zh": "中华人民共和国示范出口法",
                                "mirror_path": "",
                            },
                            {
                                "law_id": "cn_04_902",
                                "module": "CnLawNational.S.Administrative.S902",
                                "short_title": "示范单文件法",
                                "title_zh": "中华人民共和国示范单文件法",
                                "mirror_path": "",
                            },
                            {
                                "law_id": "cn_02_903",
                                "module": "CnLawNational.S.Constitutional.S903",
                                "short_title": "示范决定",
                                "title_zh": "示范决定",
                                "mirror_path": "",
                            },
                            {
                                "law_id": "cn_04_904",
                                "module": "CnLawNational.S.Administrative.S904",
                                "short_title": "示范越界法",
                                "title_zh": "示范越界法",
                                "mirror_path": "",
                            },
                        ]
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
                newline="\n",
            )

            # Non-mocked scan_deep_semantics_conflicts across per_article_dir and single_md
            mod1 = sandbox / "CnLaw" / "Semantics" / "Economic" / "DemoExport.lean"
            mod1.parent.mkdir(parents=True, exist_ok=True)
            mod1.write_text(
                """/-!
# 《示范出口法》第33条罚则倒挂
-/
namespace CnLaw.Semantics.DemoExport

/-- 第 33 条罚则倒挂：引文“出口经营者未取得许可出口管制物项的，由国家出口管制管理部门责令停止违法行为，没收违法所得”存在边界倒挂。 -/
theorem art33_penalty_inversion : True := True.intro

end CnLaw.Semantics.DemoExport
""",
                encoding="utf-8",
                newline="\n",
            )
            mod2 = sandbox / "CnLaw" / "Semantics" / "Administrative" / "DemoSingleMd.lean"
            mod2.parent.mkdir(parents=True, exist_ok=True)
            mod2.write_text(
                """/-!
# 《示范单文件法》第2条程序冲突
-/
namespace CnLaw.Semantics.DemoSingleMd

/-- 第 2 条程序死锁：引文“应当由两名以上执法人员出示执法证件”存在冲突。 -/
theorem art2_procedure_deadlock : True := True.intro

end CnLaw.Semantics.DemoSingleMd
""",
                encoding="utf-8",
                newline="\n",
            )

            found = bdl.scan_deep_semantics_conflicts(sandbox)
            by_law = {item["law"]: item for item in found}
            self.assertEqual(
                by_law["示范出口法"]["quote"],
                "出口经营者未取得许可出口管制物项的，由国家出口管制管理部门责令停止违法行为，没收违法所得",
            )
            self.assertEqual(
                by_law["示范单文件法"]["quote"],
                "应当由两名以上执法人员出示执法证件",
            )

            # Unnumbered single_md decision parses into "body"
            unnum_res = bdl.extract_verified_article_texts(sandbox, law_id="cn_02_903", article_keys=["body"])
            self.assertTrue(any("为了便于实施相关法律" in t for t in unnum_res["full_texts"]))

            # Traversal escape raises ValueError and is NOT silently swallowed by _verified_deep_semantics_quote
            with self.assertRaises(ValueError):
                bdl.extract_verified_article_texts(sandbox, law_id="cn_04_904", article_keys=["1"])
            with self.assertRaises(ValueError):
                bdl._verified_deep_semantics_quote(
                    sandbox,
                    "示范越界法",
                    [1],
                    ["外部越界文本。"],
                    statutes_cache=bdl._statutes(sandbox),
                    parsed_corpus_cache={},
                    official_cache={},
                )

            # Tampered corpus file checksum mismatch must also fail closed (never silently swallowed)
            single_path.write_text("# 示范单文件法\n\n第二条　被篡改的正文。\n", encoding="utf-8", newline="\n")
            with self.assertRaises(ValueError):
                bdl._verified_deep_semantics_quote(
                    sandbox,
                    "示范单文件法",
                    [2],
                    ["被篡改的正文"],
                    statutes_cache=bdl._statutes(sandbox),
                    parsed_corpus_cache={},
                    official_cache={},
                )

            # Live repo check: real national corpus laws (per_article_dir & single_md) resolve without error
            export_res = bdl.extract_verified_article_texts(ROOT, law_id="cn_05_059", article_keys=["33"])
            self.assertTrue(export_res["full_texts"], "cn_05_059 Art 33 must load from corpus/national/cn_05_059")
            single_live = bdl.extract_verified_article_texts(ROOT, law_id="cn_02_008", article_keys=["body"])
            self.assertTrue(single_live["full_texts"], "cn_02_008 single_md must load from corpus/national/cn_02_008")

    def test_review_decision_events_advance_ledger_and_fail_closed(self) -> None:
        import build_review

        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / "results").mkdir(parents=True)
            (root / "results" / "faults.json").write_text(
                json.dumps(
                    [
                        {
                            "id": "111111111111",
                            "citation_zh": "《劳动合同法》第47条",
                            "kind": "non-monotone-cliff",
                            "reviewStatus": "confirmed",
                            "taxonomy": "legislativeDefect",
                            "explanation_zh": "核心既有确认样本。",
                            "lean_file": "CnLaw/Semantics/Demo.lean",
                            "lean_decl": "CnLaw.Semantics.Demo.core_thm",
                        }
                    ],
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            sem_dir = root / "reports" / "national_300_semantic_audit"
            sem_dir.mkdir(parents=True)
            sem_rows = [
                {
                    "id": "aaaaaaaaaaaa",
                    "short_title": "矿产资源法",
                    "articles": [64],
                    "department": "生态环境法",
                    "category": "arithmetic_or_penalty_inversion",
                    "severity": "high",
                    "headline": "矿产资源法第64条罚款上限倒挂",
                    "analysis": "十万元临界点倒挂。",
                },
                {
                    "id": "bbbbbbbbbbbb",
                    "short_title": "刑法",
                    "articles": [69],
                    "department": "刑法",
                    "category": "arithmetic_or_penalty_inversion",
                    "severity": "high",
                    "headline": "刑法第69条并罚吸收比较",
                    "analysis": "拘役与有期徒刑月数比较。",
                },
                {
                    "id": "cccccccccccc",
                    "short_title": "仲裁法",
                    "articles": [67, 82],
                    "department": "诉讼与非诉讼程序法",
                    "category": "logical_contradiction_or_deadlock",
                    "severity": "high",
                    "headline": "仲裁法第67条盖章与临时仲裁衔接",
                    "analysis": "临时仲裁裁决书盖章要件。",
                },
                {
                    "id": "dddddddddddd",
                    "short_title": "慈善法",
                    "articles": [41],
                    "department": "社会法",
                    "category": "ambiguity_or_gap",
                    "severity": "standard",
                    "headline": "慈善法第41条捐赠地连接点",
                    "analysis": "互联网承诺捐赠地。",
                },
            ]
            (sem_dir / "survived_candidates.jsonl").write_text(
                "\n".join(json.dumps(r, ensure_ascii=False) for r in sem_rows) + "\n",
                encoding="utf-8",
            )
            data_dir = root / "results" / "national_300_semantic_audit"
            data_dir.mkdir(parents=True)
            (data_dir / "proof_index_part_a.json").write_text(
                json.dumps(
                    {
                        "summary": {
                            "total_candidates": 4,
                            "lean_proved_new": 2,
                            "lean_proved_existing": 0,
                            "doctrinal_review_only": 2,
                        },
                        "items": [
                            {
                                "candidate_id": "aaaaaaaaaaaa",
                                "proof_status": "lean_proved_new",
                                "lean_file": "CnLaw/Findings/NationalAudit/Ecology.lean",
                                "theorems": ["CnLaw.Findings.NationalAudit.Ecology.mineral_cliff"],
                            },
                            {
                                "candidate_id": "bbbbbbbbbbbb",
                                "proof_status": "lean_proved_new",
                                "lean_file": "CnLaw/Findings/NationalAudit/Criminal.lean",
                                "theorems": ["CnLaw.Findings.NationalAudit.Criminal.art69_merge"],
                            },
                            {
                                "candidate_id": "cccccccccccc",
                                "proof_status": "doctrinal_review_only",
                                "lean_file": "",
                                "theorems": [],
                            },
                            {
                                "candidate_id": "dddddddddddd",
                                "proof_status": "doctrinal_review_only",
                                "lean_file": "",
                                "theorems": [],
                            },
                        ],
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            events_path = data_dir / "review_events.jsonl"

            def write_events(rows: list[dict]) -> None:
                events_path.write_text(
                    "\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n",
                    encoding="utf-8",
                )

            # 1. Opinions and claims alone NEVER change confirmed/candidate counts.
            base_events = [
                {"issue": 446, "comment": 1001, "ids": ["dddddddddddd"], "kind": "opinion", "note": "仅讨论意见"},
                {"issue": 447, "comment": 1002, "ids": ["aaaaaaaaaaaa"], "kind": "claim", "note": "仅认领复核"},
            ]
            write_events(base_events)
            l0 = bdl.build_ledger(root)
            self.assertEqual(set(l0["buckets"].keys()), {"confirmed", "candidate_to_review"})
            self.assertEqual(l0["summary"]["confirmed_total"], 1)
            self.assertEqual(l0["summary"]["candidate_to_review_total"], 4)
            self.assertNotIn("resolved_false_positive_total", l0["summary"])
            self.assertEqual(l0["summary"]["review_progress_pct"], 20.0)

            # 2. Valid human decision events advance confirmed, falsePositive, and department rollups.
            valid_decisions = [
                *base_events,
                {
                    "issue": 447,
                    "comment": 2001,
                    "ids": ["aaaaaaaaaaaa"],
                    "kind": "decision",
                    "disposition": "legislativeDefect",
                    "reviewer": "@ecology-lead",
                    "note": "经独立法学复核确认第64条罚款上限倒挂",
                },
                {
                    "issue": 448,
                    "comment": 2002,
                    "ids": ["bbbbbbbbbbbb"],
                    "kind": "decision",
                    "disposition": "falsePositive",
                    "reviewer": "@criminal-lead",
                    "note": "经独立法学复核判定属刑种评价前提偏差",
                },
                {
                    "issue": 449,
                    "comment": 2003,
                    "ids": ["cccccccccccc"],
                    "kind": "decision",
                    "disposition": "constructiveLeave",
                    "reviewer": "@procedural-lead",
                    "note": "经独立法学复核确认临时仲裁规则属有意留白",
                },
            ]
            write_events(valid_decisions)
            l1 = bdl.build_ledger(root, include_source_proofs=True)
            s1 = l1["summary"]
            self.assertEqual(set(l1["buckets"].keys()), {"confirmed", "candidate_to_review", "resolved_false_positive"})
            self.assertEqual(s1["total_deduplicated"], 5)
            self.assertEqual(s1["confirmed_total"], 3)
            self.assertEqual(s1["confirmed_by_taxonomy"], {
                "legislativeDefect": 2,
                "interpretiveGap": 0,
                "constructiveLeave": 1,
            })
            self.assertEqual(s1["resolved_false_positive_total"], 1)
            self.assertEqual(s1["adjudicated_total"], 4)
            self.assertEqual(s1["candidate_to_review_total"], 1)
            self.assertEqual(s1["review_progress_pct"], 80.0)

            by_pid = {item["primary_id"]: item for item in l1["items"]}
            self.assertEqual(by_pid["aaaaaaaaaaaa"]["review_bucket"], "confirmed")
            self.assertEqual(by_pid["aaaaaaaaaaaa"]["taxonomy"], "legislativeDefect")
            self.assertEqual(by_pid["aaaaaaaaaaaa"]["adjudication"]["reviewer"], "@ecology-lead")
            self.assertEqual(by_pid["bbbbbbbbbbbb"]["review_bucket"], "resolved_false_positive")
            self.assertEqual(by_pid["bbbbbbbbbbbb"]["taxonomy"], "falsePositive")
            self.assertEqual(by_pid["cccccccccccc"]["review_bucket"], "confirmed")
            self.assertEqual(by_pid["cccccccccccc"]["taxonomy"], "constructiveLeave")
            self.assertEqual(by_pid["dddddddddddd"]["review_bucket"], "candidate_to_review")
            self.assertNotIn("adjudication", by_pid["dddddddddddd"])

            by_dept = {d["department"]: d for d in l1["by_department"]}
            self.assertEqual((by_dept["生态环境法"]["confirmed"], by_dept["生态环境法"]["candidate_to_review"]), (1, 0))
            self.assertEqual(
                (by_dept["刑法"]["confirmed"], by_dept["刑法"]["resolved_false_positive"], by_dept["刑法"]["candidate_to_review"]),
                (0, 1, 0),
            )
            self.assertEqual((by_dept["诉讼与非诉讼程序法"]["confirmed"], by_dept["诉讼与非诉讼程序法"]["candidate_to_review"]), (1, 0))
            self.assertEqual((by_dept["社会法"]["confirmed"], by_dept["社会法"]["candidate_to_review"]), (1, 1))

            # check_topic_ledger and build_review.questions both accept adjudicated buckets cleanly.
            (root / bdl.LEDGER_OUTPUT_REL).write_text(bdl.render_ledger_json(root), encoding="utf-8", newline="\n")
            self.assertEqual(bdl.check_topic_ledger(root), 0)
            groups = build_review.questions(l1, [], [], [], [])
            q_by_id = {row["id"]: row for grp in groups for row in grp}
            self.assertEqual(q_by_id["aaaaaaaaaaaa"]["status"], "confirmed")
            self.assertFalse(build_review.is_open(q_by_id["aaaaaaaaaaaa"]))
            self.assertEqual(q_by_id["bbbbbbbbbbbb"]["status"], "decision")
            self.assertFalse(build_review.is_open(q_by_id["bbbbbbbbbbbb"]))
            self.assertTrue(build_review.is_open(q_by_id["dddddddddddd"]))

            # 3. Unproved legislativeDefect succeeds only with an explicit reviewed PR.
            unproved_ld = {
                "issue": 446,
                "comment": 2004,
                "ids": ["dddddddddddd"],
                "kind": "decision",
                "disposition": "legislativeDefect",
                "reviewer": "@social-lead",
                "note": "附新证明 PR 确认立法技术瑕疵",
            }
            write_events([unproved_ld])
            with self.assertRaises(ValueError):
                bdl.build_ledger(root)
            write_events([dict(unproved_ld, pr=3100)])
            l_pr = bdl.build_ledger(root)
            self.assertEqual(l_pr["summary"]["confirmed_total"], 2)

            # 4. Fail-closed rejections: unknown id, wrong dept issue, missing reviewer, conflicting dispositions.
            bad_cases = [
                [{"issue": 447, "comment": 3001, "ids": ["ffffffffffff"], "kind": "decision",
                  "disposition": "falsePositive", "reviewer": "@lead", "note": "未知编号"}],
                [{"issue": 443, "comment": 3002, "ids": ["aaaaaaaaaaaa"], "kind": "decision",
                  "disposition": "falsePositive", "reviewer": "@lead", "note": "部门议题错配"}],
                [{"issue": 447, "comment": 3003, "ids": ["aaaaaaaaaaaa"], "kind": "decision",
                  "disposition": "falsePositive", "note": "缺少复核人"}],
                [{"issue": 447, "comment": 3004, "ids": ["aaaaaaaaaaaa"], "kind": "opinion",
                  "disposition": "falsePositive", "note": "意见不可夹带定性"}],
                [
                    {"issue": 447, "comment": 3005, "ids": ["aaaaaaaaaaaa"], "kind": "decision",
                     "disposition": "legislativeDefect", "reviewer": "@a", "note": "定性一"},
                    {"issue": 447, "comment": 3006, "ids": ["aaaaaaaaaaaa"], "kind": "decision",
                     "disposition": "falsePositive", "reviewer": "@b", "note": "冲突定性二"},
                ],
                [{"issue": 446, "comment": 3007, "ids": ["111111111111"], "kind": "decision",
                  "disposition": "constructiveLeave", "reviewer": "@lead", "note": "与核心既有定性冲突"}],
            ]
            for case in bad_cases:
                with self.subTest(case=case):
                    write_events(case)
                    with self.assertRaises(ValueError):
                        bdl.build_ledger(root)

    def test_securities_art181_summary_corrected_and_skeptic_reason_passthrough(self) -> None:
        item = next(e for e in self.items if e["primary_id"] == "46d599163928")
        self.assertNotIn("比例罚上限会低于未发行定额罚下限", item["summary_zh"])
        for token in (
            "低于200万元",
            "低于2000万元",
            "全区间倒挂",
            "上下限同步倒挂",
            "恰为200万元",
            "恰为2000万元",
        ):
            self.assertIn(token, item["summary_zh"])
        rows = [
            json.loads(line)
            for line in (ROOT / "reports/national_300_semantic_audit/survived_candidates.jsonl")
            .read_text(encoding="utf-8")
            .splitlines()
            if line.strip()
        ]
        by_id = {row["id"]: row for row in rows}
        self.assertEqual(item.get("skeptic_reason_zh"), by_id["46d599163928"]["skeptic_reason"].strip())

        # Channel-wide passthrough also covers non-target rows (the first surviving candidate).
        by_pid = {entry["primary_id"]: entry for entry in self.items}
        first_id = "50e12266ef65"
        self.assertIn(first_id, by_pid)
        self.assertEqual(
            by_pid[first_id].get("skeptic_reason_zh"),
            by_id[first_id]["skeptic_reason"].strip(),
        )
        self.assertEqual(by_pid[first_id]["summary_zh"], by_id[first_id]["analysis"].strip())


class SecuritiesArt181ErrataTests(unittest.TestCase):
    ORIGINAL_ANALYSIS = (
        "同一条款以“是否已经发行”区分责任，尚未发行采用200万元至2000万元的定额罚，"
        "已经发行却采用非法所募资金10%至1倍的比例罚，且未设最低罚款兜底。"
        "当非法所募资金低于2000万元时，比例罚上限会低于未发行定额罚下限，"
        "导致结果加重情形反而可能处罚更轻。即使考虑其他返还义务，"
        "罚款区间本身的轻重倒挂仍然成立，属于罚则结构缺陷。"
    )

    def test_historical_reports_preserve_original_analysis(self) -> None:
        for rel in (
            "reports/national_300_semantic_audit/survived_candidates.jsonl",
            "reports/national_300_semantic_audit/all_screened.jsonl",
            "reports/national_300_semantic_audit/03_civil_commercial.md",
            "reports/national_300_semantic_audit/README.md",
        ):
            raw = (ROOT / rel).read_bytes()
            self.assertFalse(raw.startswith(b"\xef\xbb\xbf"), f"BOM forbidden in {rel}")
            self.assertNotIn(b"\r\n", raw, f"CRLF forbidden in {rel}")
            text = raw.decode("utf-8")
            self.assertIn(self.ORIGINAL_ANALYSIS, text, rel)
            self.assertNotIn("上下限同步倒挂", text, rel)
        for rel in (
            "reports/national_300_semantic_audit/survived_candidates.jsonl",
            "reports/national_300_semantic_audit/all_screened.jsonl",
        ):
            rows = [
                json.loads(line)
                for line in (ROOT / rel).read_text(encoding="utf-8").splitlines()
                if line.strip()
            ]
            row = next(r for r in rows if r["id"] == "46d599163928")
            self.assertEqual(row["analysis"], self.ORIGINAL_ANALYSIS)

    def _build_item(
        self,
        *,
        analysis="默认分析文本。",
        skeptic_reason="反方理由保持可回查。",
        omit_analysis=False,
        omit_skeptic=False,
        errata_bytes=None,
    ) -> dict:
        import review_ledger as rl

        if errata_bytes is None:
            errata_bytes = (ROOT / rl.SCREENING_ERRATA_REL).read_bytes()
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            sem_dir = root / "reports" / "national_300_semantic_audit"
            sem_dir.mkdir(parents=True)
            row = {
                "id": "46d599163928",
                "short_title": "证券法",
                "articles": [181],
                "department": "民法商法",
                "category": "arithmetic_cliff_or_inversion",
                "severity": "high",
                "headline": "证券法第181条合成校验",
            }
            if not omit_analysis:
                row["analysis"] = analysis
            if not omit_skeptic:
                row["skeptic_reason"] = skeptic_reason
            (sem_dir / "survived_candidates.jsonl").write_text(
                json.dumps(row, ensure_ascii=False) + "\n",
                encoding="utf-8",
                newline="\n",
            )
            errata_path = root / rl.SCREENING_ERRATA_REL
            errata_path.parent.mkdir(parents=True)
            errata_path.write_bytes(errata_bytes)
            ledger = bdl.build_ledger(root)
            return next(item for item in ledger["items"] if item["primary_id"] == "46d599163928")

    def test_errata_matches_exact_original_in_build_ledger(self) -> None:
        import hashlib
        import review_ledger as rl

        errata = rl.load_screening_errata(ROOT)
        source = "reports/national_300_semantic_audit/survived_candidates.jsonl"
        entry = errata[(source, "46d599163928", "analysis")]
        self.assertEqual(entry["original"], self.ORIGINAL_ANALYSIS)
        self.assertIn("低于200万元", entry["corrected"])
        self.assertIn("低于2000万元", entry["corrected"])
        self.assertIn("上下限同步倒挂", entry["corrected"])
        corrected = rl.apply_screening_errata(errata, source, "46d599163928", "analysis", self.ORIGINAL_ANALYSIS)
        self.assertEqual(corrected, entry["corrected"])

        matched = self._build_item(analysis=self.ORIGINAL_ANALYSIS)
        self.assertEqual(matched["summary_zh"], entry["corrected"])
        self.assertEqual(matched["skeptic_reason_zh"], "反方理由保持可回查。")

        changed = self.ORIGINAL_ANALYSIS + "另加一段新文字。"
        mismatched = self._build_item(analysis=changed)
        self.assertEqual(mismatched["summary_zh"], changed)
        self.assertNotIn("上下限同步倒挂", mismatched["summary_zh"])

        # Registration S / input S' (trailing space): exact match fails and display trims back to S.
        trailing = self.ORIGINAL_ANALYSIS + " "
        not_matched = self._build_item(analysis=trailing)
        self.assertEqual(not_matched["summary_zh"], self.ORIGINAL_ANALYSIS)
        self.assertNotIn("上下限同步倒挂", not_matched["summary_zh"])
        self.assertEqual(not_matched["skeptic_reason_zh"], "反方理由保持可回查。")

        # Registration S' / input S' with matching hash: exact match applies.
        custom_entry = dict(
            entry,
            original=trailing,
            original_sha256=hashlib.sha256(trailing.encode("utf-8")).hexdigest(),
        )
        custom_errata = (json.dumps(custom_entry, ensure_ascii=False) + "\n").encode("utf-8")
        matched_padded = self._build_item(analysis=trailing, errata_bytes=custom_errata)
        self.assertEqual(matched_padded["summary_zh"], entry["corrected"])
        self.assertEqual(matched_padded["skeptic_reason_zh"], "反方理由保持可回查。")

        for padded in (" " + self.ORIGINAL_ANALYSIS, self.ORIGINAL_ANALYSIS + "\n"):
            with self.subTest(padded=repr(padded[:16] + "..." + padded[-16:])):
                not_matched = self._build_item(analysis=padded)
                self.assertEqual(not_matched["summary_zh"], self.ORIGINAL_ANALYSIS)
                self.assertNotIn("上下限同步倒挂", not_matched["summary_zh"])
                self.assertEqual(not_matched["skeptic_reason_zh"], "反方理由保持可回查。")

    def test_summary_fallback_for_missing_blank_analysis_and_skeptic(self) -> None:
        title = "证券法第181条合成校验"
        cases = (
            ("omitted analysis", dict(omit_analysis=True, skeptic_reason="  反方理由甲  "), "反方理由甲", "反方理由甲"),
            ("null analysis", dict(analysis=None, skeptic_reason="\t反方理由乙\n"), "反方理由乙", "反方理由乙"),
            ("empty analysis", dict(analysis="", skeptic_reason=" 反方理由丙 "), "反方理由丙", "反方理由丙"),
            ("blank analysis", dict(analysis="   ", skeptic_reason=" 反方理由丁 "), "反方理由丁", "反方理由丁"),
            ("blank both", dict(analysis="   ", skeptic_reason="   "), title, ""),
            ("blank analysis null skeptic", dict(analysis=" \t\n ", skeptic_reason=None), title, ""),
            ("blank analysis omitted skeptic", dict(analysis="   ", omit_skeptic=True), title, ""),
            ("omitted analysis blank skeptic", dict(omit_analysis=True, skeptic_reason="   "), title, ""),
        )
        for label, kwargs, expected_summary, expected_skeptic in cases:
            with self.subTest(case=label):
                item = self._build_item(**kwargs)
                self.assertEqual(item["summary_zh"], expected_summary)
                self.assertEqual(item["skeptic_reason_zh"], expected_skeptic)


class SkepticReasonPassthroughTests(unittest.TestCase):
    def test_build_ledger_passes_through_and_tolerates_missing_or_blank(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            sem_dir = root / "reports" / "national_300_semantic_audit"
            sem_dir.mkdir(parents=True)
            rows = [
                {
                    "id": "aaaaaaaaaaaa",
                    "short_title": "证券法",
                    "articles": [181],
                    "department": "民法商法",
                    "category": "arithmetic_cliff_or_inversion",
                    "severity": "high",
                    "headline": "合成样例一",
                    "analysis": "主分析文本保持原样。",
                    "skeptic_reason": "  反方提示：200万与2000万阈值应区分。  ",
                },
                {
                    "id": "bbbbbbbbbbbb",
                    "short_title": "证券法",
                    "articles": [180],
                    "department": "民法商法",
                    "category": "arithmetic_cliff_or_inversion",
                    "severity": "standard",
                    "headline": "合成样例二",
                    "analysis": "主分析文本二。",
                },
                {
                    "id": "cccccccccccc",
                    "short_title": "证券法",
                    "articles": [179],
                    "department": "民法商法",
                    "category": "arithmetic_cliff_or_inversion",
                    "severity": "standard",
                    "headline": "合成样例三",
                    "analysis": "主分析文本三。",
                    "skeptic_reason": None,
                },
                {
                    "id": "dddddddddddd",
                    "short_title": "证券法",
                    "articles": [178],
                    "department": "民法商法",
                    "category": "arithmetic_cliff_or_inversion",
                    "severity": "standard",
                    "headline": "合成样例四",
                    "analysis": "",
                    "skeptic_reason": "分析为空时仍保留反方理由。",
                },
                {
                    "id": "eeeeeeeeeeee",
                    "short_title": "证券法",
                    "articles": [177],
                    "department": "民法商法",
                    "category": "arithmetic_cliff_or_inversion",
                    "severity": "standard",
                    "headline": "合成样例五",
                    "analysis": "主分析文本五。",
                    "skeptic_reason": "   ",
                },
            ]
            (sem_dir / "survived_candidates.jsonl").write_text(
                "\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n",
                encoding="utf-8",
                newline="\n",
            )
            ledger = bdl.build_ledger(root)
            by_pid = {item["primary_id"]: item for item in ledger["items"]}
            self.assertEqual(by_pid["aaaaaaaaaaaa"]["summary_zh"], "主分析文本保持原样。")
            self.assertEqual(
                by_pid["aaaaaaaaaaaa"]["skeptic_reason_zh"],
                "反方提示：200万与2000万阈值应区分。",
            )
            self.assertEqual(by_pid["bbbbbbbbbbbb"]["skeptic_reason_zh"], "")
            self.assertEqual(by_pid["cccccccccccc"]["skeptic_reason_zh"], "")
            self.assertEqual(by_pid["dddddddddddd"]["summary_zh"], "分析为空时仍保留反方理由。")
            self.assertEqual(
                by_pid["dddddddddddd"]["skeptic_reason_zh"],
                "分析为空时仍保留反方理由。",
            )
            self.assertEqual(by_pid["eeeeeeeeeeee"]["skeptic_reason_zh"], "")

    def test_merge_into_preserves_incoming_skeptic_reason(self) -> None:
        target = bdl._make_entry(
            {
                "source_channel": "core_deep_audit",
                "source_id": "core001",
                "law": "证券法",
                "articles": [181],
                "citation_zh": "《证券法》第181条",
                "department": "民法商法",
                "topic_class": "arithmetic_or_penalty_inversion",
                "raw_kind": "penalty-inversion",
                "priority": "high",
                "title_zh": "核心标题",
                "summary_zh": "核心摘要。",
                "summary_en": "",
                "counterexample_zh": "",
                "quote": "",
                "official_url": "",
                "has_lean_proof": False,
                "lean_file": "",
                "lean_theorems": [],
                "review_bucket": "confirmed",
                "taxonomy": "legislativeDefect",
            }
        )
        self.assertEqual(target["skeptic_reason_zh"], "")
        incoming = {
            "source_channel": "national_semantic_300",
            "source_id": "aaaaaaaaaaaa",
            "law": "证券法",
            "articles": [181],
            "citation_zh": "《证券法》第181条",
            "department": "民法商法",
            "topic_class": "arithmetic_or_penalty_inversion",
            "raw_kind": "arithmetic_cliff_or_inversion",
            "priority": "high",
            "title_zh": "语义标题",
            "summary_zh": "语义摘要。",
            "summary_en": "",
            "counterexample_zh": "",
            "skeptic_reason_zh": "反方纠偏说明。",
            "quote": "",
            "official_url": "",
            "has_lean_proof": False,
            "lean_file": "",
            "lean_theorems": [],
            "review_bucket": "candidate_to_review",
            "taxonomy": None,
        }
        bdl._merge_into(target, incoming)
        self.assertEqual(target["skeptic_reason_zh"], "反方纠偏说明。")
        # Merging keeps the first non-empty value; distinct later reasons are not concatenated.
        bdl._merge_into(
            target,
            dict(incoming, source_id="bbbbbbbbbbbb", skeptic_reason_zh="另一条不同理由。"),
        )
        self.assertEqual(target["skeptic_reason_zh"], "反方纠偏说明。")

    def test_disagree_on_type_signature_and_safe_name_boundary_fix(self) -> None:
        # `_SEM_SAFE_NAME_RE` must filter `agree` theorems without swallowing `disagree` / `disagreement`.
        self.assertIsNotNone(bdl._SEM_SAFE_NAME_RE.search("readings_agree"))
        self.assertIsNotNone(bdl._SEM_SAFE_NAME_RE.search("agree_on_normal"))
        self.assertIsNone(bdl._SEM_SAFE_NAME_RE.search("readings_disagree"))
        self.assertIsNone(bdl._SEM_SAFE_NAME_RE.search("warning_disagreement"))
        self.assertIsNone(bdl._SEM_SAFE_NAME_RE.search("art138_ban_disagreeOn"))

        with tempfile.TemporaryDirectory() as tmp:
            sandbox = pathlib.Path(tmp)
            mod = sandbox / "CnLaw" / "Semantics" / "CivilCommercial" / "DisagreeDemo.lean"
            mod.parent.mkdir(parents=True)
            mod.write_text(
                """/-!
# 《示范证券基金法》第58条口径核验
-/
namespace CnLaw.Semantics.DisagreeDemo

/-- 第58条在恰达最低门槛处，严格大于与含本数两种读法相反（旧注含语义扫雷应自动清洗）。 -/
theorem open_end_witness :
    Interpretation.DisagreeOn (fun n : Nat => n > 0) (fun n => n ≥ 10) (fun n => n > 10) := by
  exact ⟨10, by omega, Or.inl ⟨by omega, by omega⟩⟩

/-- 防误报；不作为缺陷入库。合成对照分歧不入总清单。 -/
theorem synthetic_disclaimed_disagree :
    Interpretation.DisagreeOn (fun _ : Nat => True) (fun _ => True) (fun _ => False) := by
  exact ⟨0, trivial, Or.inl ⟨trivial, id⟩⟩

/-- 不同省份无冲突，否定 DisagreeOn 不应被误抓。 -/
theorem different_provinces_no_conflict :
    ¬ Interpretation.DisagreeOn (fun _ : Nat => True) (fun _ => True) (fun _ => True) := by
  intro h; rcases h with ⟨_, _, h1 | h2⟩ <;> exact h1.2 h1.1

/-- 公路法式朴素命名倒挂定理。 -/
theorem inversion_iff : True := True.intro

end CnLaw.Semantics.DisagreeDemo
""",
                encoding="utf-8",
                newline="\n",
            )
            found = bdl.scan_deep_semantics_conflicts(sandbox)
            thms = {t for row in found for t in row["lean_theorems"]}
            self.assertIn("CnLaw.Semantics.DisagreeDemo.open_end_witness", thms)
            self.assertIn("CnLaw.Semantics.DisagreeDemo.inversion_iff", thms)
            self.assertNotIn("CnLaw.Semantics.DisagreeDemo.synthetic_disclaimed_disagree", thms)
            self.assertNotIn("CnLaw.Semantics.DisagreeDemo.different_provinces_no_conflict", thms)
            for row in found:
                self.assertNotIn("扫雷", row["title_zh"])
                self.assertNotIn("扫雷", row["summary_zh"])

    def test_live_ledger_surfaces_previously_missed_disagree_on_and_conflict_theorems(self) -> None:
        all_thms = {
            t
            for item in bdl.build_ledger(ROOT)["items"]
            for t in item.get("lean_theorems", [])
        }
        for expected_thm in (
            "CnLaw.Semantics.Constitutional.Election.Procedure.preliminary_cannot_reduce",
            "CnLaw.Semantics.Notarization.Practice.age_intersection",
            "CnLaw.Semantics.SecuritiesFunds.PublicOffering.open_end_witness",
            "CnLaw.Semantics.HighwayFine.inversion_iff",
            "CnLaw.Semantics.Legislation.CompetenceReview.no_window",
        ):
            self.assertIn(expected_thm, all_thms, f"Expected proved theorem missing from ledger: {expected_thm}")


if __name__ == "__main__":
    unittest.main()
