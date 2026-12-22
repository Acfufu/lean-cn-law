#!/usr/bin/env python3
"""Unit and live-repository tests for article-level deep semantic coverage,
unregistered AST backfill discovery, 4-layer article coverage matrix, and
24-way zero-collision Swarm partitioning.
"""

from __future__ import annotations

import contextlib
import hashlib
import io
import json
from pathlib import Path
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import article_coverage_matrix as acm  # noqa: E402
import semantic_coverage as sc  # noqa: E402


class SemanticCoverageUpgradeTests(unittest.TestCase):
    def setUp(self) -> None:
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

        statutes = [
            {
                "law_id": "cn_05_001",
                "title_zh": "中华人民共和国测试经济法",
                "short_title": "测试经济法",
                "department": "经济法",
                "department_en": "Economic",
                "effective_date": "2024-01-01",
                "mirror_path": "法律/测试经济法",
                "article_count": 3,
                "module": "CnLawNational.S.Economic.S001",
            },
            {
                "law_id": "cn_06_001",
                "title_zh": "中华人民共和国测试社会法",
                "short_title": "测试社会法",
                "department": "社会法",
                "department_en": "Social",
                "effective_date": "2023-05-01",
                "mirror_path": "法律/测试社会法",
                "article_count": 4,
                "module": "CnLawNational.S.Social.S001",
            },
        ]
        idx_path = self.root / "reports/national_300_skeleton_index.json"
        idx_path.parent.mkdir(parents=True)
        idx_path.write_text(
            json.dumps({"statutes": statutes, "totals": {"live_statutes": 2}}, ensure_ascii=False),
            encoding="utf-8",
        )

        # Economic law: 3 live articles (1, 2, 2_1) + 1 repealed (3)
        econ_s = self.root / "CnLawNational/S/Economic/S001.lean"
        econ_s.parent.mkdir(parents=True)
        econ_s.write_text(
            'def s_1 : Sec := ⟨"cn_05_001#art1", "cn_05_001", 1, .inForce, [("1", .inForce)], []⟩\n'
            'def s_2 : Sec := ⟨"cn_05_001#art2", "cn_05_001", 2, .inForce, [("1", .inForce)], [.discretionaryMay]⟩\n'
            'def s_2_1 : Sec := ⟨"cn_05_001#art2_1", "cn_05_001", 2, .inForce, [("1", .inForce)], []⟩\n'
            'def s_3 : Sec := ⟨"cn_05_001#art3", "cn_05_001", 3, .repealed, []⟩\n',
            encoding="utf-8",
        )

        # Social law: 4 live articles (10, 20, 31, 89)
        soc_s = self.root / "CnLawNational/S/Social/S001.lean"
        soc_s.parent.mkdir(parents=True)
        soc_s.write_text(
            'def s_10 : Sec := ⟨"cn_06_001#art10", "cn_06_001", 10, .inForce, [("1", .inForce)], []⟩\n'
            'def s_20 : Sec := ⟨"cn_06_001#art20", "cn_06_001", 20, .inForce, [("1", .inForce)], []⟩\n'
            'def s_31 : Sec := ⟨"cn_06_001#art31", "cn_06_001", 31, .inForce, [("1", .inForce)], []⟩\n'
            'def s_89 : Sec := ⟨"cn_06_001#art89", "cn_06_001", 89, .inForce, [("1", .inForce)], []⟩\n',
            encoding="utf-8",
        )

        # Registered theorem on cn_05_001 art 1; unregistered modeled articles on art 2, 2_1, and cn_06_001 arts 31 & 89
        econ_sem = self.root / "CnLaw/Semantics/Economic/SampleModel.lean"
        econ_sem.parent.mkdir(parents=True)
        econ_sem.write_text(
            "/- Nested comment decoy with unpaired quote \" and -- line marker inside block\n"
            "   @[legal_source] def fakeCommented := ⟨.registered \"cn_06_001\", \"2023-05-01\", (.ordinary 10), \"1\"⟩\n"
            "   /- inner nested \" -- still inside -/\n"
            "-/\n"
            "-- @[legal_source] def lineCommentDecoy := ⟨.registered \"cn_06_001\", \"2023-05-01\", (.ordinary 20), \"1\"⟩\n"
            "namespace SampleEcon\n"
            "@[legal_source] def art1Src : SourceText where\n"
            '  provision := ⟨LawIdentity.registered "cn_05_001", "2024-01-01", (ArticleId.ordinary 1), "1"⟩\n'
            '  quotation := "第一条原文"\n'
            "@[legal_model] def art2Model : LegalModel Nat :=\n"
            '  ⟨{ source := ⟨.registered "cn_05_001", "2024-01-01", (.ordinary 2), "1"⟩\n'
            '     supporting := [⟨⟨.registered "cn_06_001", "2023-05-01", (.ordinary 20), "1"⟩, "背景引证不计入主建模"⟩]\n'
            '     methods := [.literal]\n'
            '     conclusion := "第二条" }, 2⟩\n'
            "@[legal_source] def art2InsSrc := art1Src.atPosition (ArticleId.inserted 2 1) \"1\" \"第二条之一\"\n"
            "theorem art1_registered (x : Nat) : x = x := rfl\n"
            "theorem art2_monotone (x : Nat) : x ≤ x + 1 := Nat.le_succ x\n"
            "theorem art2_1_bound (x : Nat) : x + 0 = x := Nat.add_zero x\n"
            "end SampleEcon\n",
            encoding="utf-8",
        )

        # Edition family import + Pass-1 exact theorem name matching (art89 should claim art89_power, not art31)
        soc_ed = self.root / "CnLaw/Semantics/Social/Editions.lean"
        soc_ed.parent.mkdir(parents=True)
        soc_ed.write_text(
            "namespace SampleSoc\n"
            "@[legal_edition_family] def socialFamily : Edition.Family Ver :=\n"
            '  ⟨"cn_06_001", [(.v2023, ⟨⟨"cn_06_001", "2023-05-01"⟩, "中华人民共和国测试社会法"⟩)]⟩\n'
            "end SampleSoc\n",
            encoding="utf-8",
        )
        soc_sem = self.root / "CnLaw/Semantics/Social/Powers.lean"
        soc_sem.write_text(
            "import CnLaw.Semantics.Social.Editions\n"
            "namespace SampleSoc\n"
            '@[legal_model] def m31 := ⟨{ source := socialFamily.source .v2023 31 "1" "第三十一条" }, 31⟩\n'
            '@[legal_model] def m89 := ⟨{ source := .fromFamily socialFamily .v2023 (.ordinary 89) "1" }, 89⟩\n'
            "theorem art89_power_iff (x : Nat) : x = x := rfl\n"
            "theorem general_scope_sound (x : Nat) : x ≤ x := Nat.le_refl x\n"
            "end SampleSoc\n",
            encoding="utf-8",
        )

        # Private-only module must NOT be reported as ready-to-backfill public theorem evidence
        priv_only = self.root / "CnLaw/Semantics/Social/PrivateOnly.lean"
        priv_only.write_text(
            "namespace PrivSoc\n"
            '@[legal_source] def s10 := ⟨LawIdentity.registered "cn_06_001", "2023-05-01", (.ordinary 10), "1"⟩\n'
            "private theorem internal_helper : True := True.intro\n"
            "end PrivSoc\n",
            encoding="utf-8",
        )

        cov_dir = self.root / "data/semantic_coverage"
        cov_dir.mkdir(parents=True)
        (cov_dir / "econ.json").write_text(
            json.dumps([
                {
                    "law_id": "cn_05_001",
                    "article": "1",
                    "module": "CnLaw.Semantics.Economic.SampleModel",
                    "theorem": "SampleEcon.art1_registered",
                }
            ]),
            encoding="utf-8",
        )

    def test_additive_article_coverage_fields_preserve_backward_compatibility(self) -> None:
        cov = sc.collect_coverage(self.root)
        # Legacy keys preserved 100%
        self.assertEqual((cov["total"], cov["covered"], cov["uncovered"]), (2, 1, 1))
        self.assertEqual(cov["by_department"], {"经济法": 1, "社会法": 0})
        self.assertEqual(cov["law_ids"], ["cn_05_001"])
        # New additive article-level totals: 3 + 4 = 7 live articles, 1 covered, 6 uncovered
        self.assertEqual(cov["total_live_articles"], 7)
        self.assertEqual(cov["covered_articles"], 1)
        self.assertEqual(cov["uncovered_articles"], 6)
        self.assertEqual(cov["article_coverage_pct"], round(100.0 * 1 / 7, 2))

        by_law = {row["law_id"]: row for row in cov["statutes"]}
        self.assertEqual(by_law["cn_05_001"]["covered_article_count"], 1)
        self.assertEqual(by_law["cn_05_001"]["uncovered_article_count"], 2)
        self.assertEqual(by_law["cn_05_001"]["article_coverage_pct"], 33.33)
        self.assertEqual(by_law["cn_06_001"]["covered_article_count"], 0)
        self.assertEqual(by_law["cn_06_001"]["uncovered_article_count"], 4)
        self.assertEqual(by_law["cn_06_001"]["article_coverage_pct"], 0.0)

    def test_uncovered_articles_cli_sorts_statutes_and_filters_single_law(self) -> None:
        out = io.StringIO()
        with patch.object(sc, "ROOT", self.root), \
                patch.object(sys, "argv", ["semantic_coverage.py", "--uncovered-articles", "--json"]), \
                contextlib.redirect_stdout(out):
            sc.main()
        payload = json.loads(out.getvalue())
        # cn_06_001 has 4 uncovered articles > cn_05_001's 2 uncovered articles
        self.assertEqual([r["law_id"] for r in payload["statutes"]], ["cn_06_001", "cn_05_001"])
        self.assertEqual(payload["total_live_articles"], 7)

        law_out = io.StringIO()
        with patch.object(sc, "ROOT", self.root), \
                patch.object(sys, "argv", ["semantic_coverage.py", "--law-id", "cn_05_001", "--uncovered-articles", "--json"]), \
                contextlib.redirect_stdout(law_out):
            sc.main()
        law_report = json.loads(law_out.getvalue())
        self.assertEqual([r["article"] for r in law_report["articles"]], ["2", "2_1"])
        self.assertEqual(law_report["registered_in_selection"], 1)
        self.assertEqual(law_report["unregistered_in_selection"], 2)

    def test_discover_unregistered_and_write_shard_roundtrip(self) -> None:
        disc = sc.discover_unregistered(self.root)
        pairs = [(r["law_id"], r["article"]) for r in disc["articles"]]
        # Finds ("cn_05_001", "2"), ("cn_05_001", "2_1"), ("cn_06_001", "31"), ("cn_06_001", "89")
        # Ignores commented decoys ("10", "20"), supporting cross-ref ("20"), and private-only module ("10")!
        self.assertEqual(
            pairs,
            [("cn_05_001", "2"), ("cn_05_001", "2_1"), ("cn_06_001", "31"), ("cn_06_001", "89")],
        )
        self.assertEqual(disc["newly_covered_laws"], ["cn_06_001"])
        by_pair = {(r["law_id"], r["article"]): r for r in disc["articles"]}
        # Pass-1 exact theorem matching ensures art 89 gets art89_power_iff and art 31 gets general_scope_sound
        self.assertEqual(by_pair[("cn_06_001", "89")]["suggested_theorem"], "SampleSoc.art89_power_iff")
        self.assertEqual(by_pair[("cn_06_001", "31")]["suggested_theorem"], "SampleSoc.general_scope_sound")

        # Write generated backfill shard directly into data/semantic_coverage/ and verify fail-closed collect_coverage!
        backfill_path = self.root / "data/semantic_coverage/backfill.json"
        out = io.StringIO()
        with patch.object(sc, "ROOT", self.root), \
                patch.object(sys, "argv", [
                    "semantic_coverage.py",
                    "--discover-unregistered",
                    "--write-shard",
                    str(backfill_path),
                    "--json",
                ]), \
                contextlib.redirect_stdout(out):
            sc.main()
        self.assertTrue(backfill_path.is_file())
        updated = sc.collect_coverage(self.root)
        self.assertEqual(updated["covered"], 2)
        self.assertEqual(updated["covered_articles"], 5)
        self.assertEqual(updated["uncovered_articles"], 2)


class ArticleCoverageMatrixTests(unittest.TestCase):
    def setUp(self) -> None:
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

        statutes = [
            {
                "law_id": "cn_03_001",
                "title_zh": "中华人民共和国甲法",
                "short_title": "甲法",
                "department": "民法商法",
                "department_en": "CivilCommercial",
                "effective_date": "2024-01-01",
                "mirror_path": "法律/甲法",
                "article_count": 5,
                "module": "CnLawNational.S.CivilCommercial.S001",
            },
            {
                "law_id": "cn_05_001",
                "title_zh": "中华人民共和国乙法",
                "short_title": "乙法",
                "department": "经济法",
                "department_en": "Economic",
                "effective_date": "2024-06-01",
                "mirror_path": "法律/乙法",
                "article_count": 3,
                "module": "CnLawNational.S.Economic.S001",
            },
            {
                "law_id": "cn_06_001",
                "title_zh": "中华人民共和国丙决定",
                "short_title": "丙决定",
                "department": "社会法",
                "department_en": "Social",
                "effective_date": "2025-01-01",
                "mirror_path": "决定/丙决定.md",
                "article_count": 1,
                "is_unnumbered_body": True,
                "module": "CnLawNational.S.Social.S001",
            },
        ]
        idx = self.root / "reports/national_300_skeleton_index.json"
        idx.parent.mkdir(parents=True)
        idx.write_text(
            json.dumps({"statutes": statutes, "totals": {"live_statutes": 3}}, ensure_ascii=False),
            encoding="utf-8",
        )

        # Skeletons (S)
        s_civ = self.root / "CnLawNational/S/CivilCommercial/S001.lean"
        s_civ.parent.mkdir(parents=True)
        s_civ.write_text(
            'def s_1 : Sec := ⟨"cn_03_001#art1", "cn_03_001", 1, .inForce, [("1", .inForce)], []⟩\n'
            'def s_2 : Sec := ⟨"cn_03_001#art2", "cn_03_001", 2, .inForce, [("1", .inForce)], [.discretionaryMay]⟩\n'
            'def s_3 : Sec := ⟨"cn_03_001#art3", "cn_03_001", 3, .inForce, [("1", .inForce)], []⟩\n'
            'def s_4 : Sec := ⟨"cn_03_001#art4", "cn_03_001", 4, .inForce, [("1", .inForce)], [.reasonableScope]⟩\n'
            'def s_5 : Sec := ⟨"cn_03_001#art5", "cn_03_001", 5, .inForce, [("1", .inForce)], []⟩\n',
            encoding="utf-8",
        )
        s_eco = self.root / "CnLawNational/S/Economic/S001.lean"
        s_eco.parent.mkdir(parents=True)
        s_eco.write_text(
            'def s_1 : Sec := ⟨"cn_05_001#art1", "cn_05_001", 1, .inForce, [("1", .inForce)], []⟩\n'
            'def s_2 : Sec := ⟨"cn_05_001#art2", "cn_05_001", 2, .inForce, [("1", .inForce)], []⟩\n'
            'def s_3 : Sec := ⟨"cn_05_001#art3", "cn_05_001", 3, .inForce, [("1", .inForce)], []⟩\n',
            encoding="utf-8",
        )
        s_soc = self.root / "CnLawNational/S/Social/S001.lean"
        s_soc.parent.mkdir(parents=True)
        s_soc.write_text(
            'def s_body : Sec := ⟨"cn_06_001#body", "cn_06_001", 0, .inForce, [("1", .inForce)], []⟩\n',
            encoding="utf-8",
        )

        # Layer-2 compiled norms (N):
        # cn_03_001 art 1: hard_computable (.duty, no discretionary markers)
        # cn_03_001 art 2: computable_with_discretion (.permission + .discretionaryMay)
        # cn_03_001 art 5: declaratory_or_discretionary (.principle only)
        n_civ = self.root / "CnLawNational/N/CivilCommercial/S001.lean"
        n_civ.parent.mkdir(parents=True)
        n_civ.write_text(
            'def i_1 : Item := ⟨⟨CnLawNational.S.CivilCommercial.S001.s_1, "1", some 0⟩, [⟨.duty, "a", "b", [], [], "", "", "", [], "q1"⟩], true⟩\n'
            'def i_2 : Item := ⟨⟨CnLawNational.S.CivilCommercial.S001.s_2, "1", some 0⟩, [⟨.permission, "a", "b", [], [], "", "", "", [], "q2"⟩], true⟩\n'
            'def i_5 : Item := ⟨⟨CnLawNational.S.CivilCommercial.S001.s_5, "1", some 0⟩, [⟨.principle, "a", "b", [], [], "", "", "", [], "q5"⟩], true⟩\n',
            encoding="utf-8",
        )

        # Layer 1 (Corpus): cn_03_001 onboarded via SHA-256-verified corpus/national/cn_03_001/source.json;
        # cn_05_001 has ONLY a partial excerpt in corpus/manifest.json (must stay needs_mirror_onboard!)
        onboard_shard = self.root / "corpus/national/cn_03_001/source.json"
        onboard_shard.parent.mkdir(parents=True)
        civ_full_md = (
            "# 中华人民共和国甲法\n\n"
            "第一条 第一条正文。\n\n"
            "第二条 第二条正文。\n\n"
            "第三条 第三条正文。\n\n"
            "第四条 第四条正文。\n\n"
            "第五条 第五条正文。\n"
        ).encode("utf-8")
        (onboard_shard.parent / "full.md").write_bytes(civ_full_md)
        civ_sha = hashlib.sha256(civ_full_md).hexdigest()
        onboard_shard.write_text(
            json.dumps({
                "sources": [{
                    "law_id": "cn_03_001",
                    "kind": "consolidated_edition",
                    "format": "single_md",
                    "file": "full.md",
                    "sha256": civ_sha,
                }]
            }),
            encoding="utf-8",
        )

        partial_bytes = "# 中华人民共和国乙法\n\n第一条 仅节录第一条。\n".encode("utf-8")
        partial_md = self.root / "corpus/partial_eco.md"
        partial_md.write_bytes(partial_bytes)
        (self.root / "corpus/manifest.json").write_text(
            json.dumps({
                "corpora": [{
                    "id": "partial_eco",
                    "norm_level": "nationalLaw",
                    "china_law_path": "法律/乙法",
                    "title_zh": "中华人民共和国乙法",
                    "effective_date": "2024-06-01",
                    "local_file": "corpus/partial_eco.md",
                    "sha256": hashlib.sha256(partial_bytes).hexdigest(),
                }]
            }, ensure_ascii=False),
            encoding="utf-8",
        )

        # Layer 2 (Deep Semantics):
        # cn_03_001 arts 1, 2, 3 registered; art 4 modeled_unregistered; art 5 unmodeled
        civ_sem = self.root / "CnLaw/Semantics/CivilCommercial/Alpha.lean"
        civ_sem.parent.mkdir(parents=True)
        civ_sem.write_text(
            "namespace Alpha\n"
            '@[legal_source] def s4 := ⟨LawIdentity.registered "cn_03_001", "2024-01-01", (.ordinary 4), "1"⟩\n'
            "theorem t1 : True := True.intro\n"
            "theorem t2 : True := True.intro\n"
            "theorem t3 : True := True.intro\n"
            "theorem t4_unreg : True := True.intro\n"
            "end Alpha\n",
            encoding="utf-8",
        )
        cov_dir = self.root / "data/semantic_coverage"
        cov_dir.mkdir(parents=True)
        (cov_dir / "alpha.json").write_text(
            json.dumps([
                {"law_id": "cn_03_001", "article": "1", "module": "CnLaw.Semantics.CivilCommercial.Alpha", "theorem": "Alpha.t1"},
                {"law_id": "cn_03_001", "article": "2", "module": "CnLaw.Semantics.CivilCommercial.Alpha", "theorem": "Alpha.t2"},
                {"law_id": "cn_03_001", "article": "3", "module": "CnLaw.Semantics.CivilCommercial.Alpha", "theorem": "Alpha.t3"},
            ]),
            encoding="utf-8",
        )

        # Layer 3 (NormVerify):
        # cn_03_001 art 1 complete, art 2 partial, art 4 sourceUnavailable, preamble art 0 ignored;
        # cn_06_001 body (art 0) complete!
        (self.root / "reports/norm_verify_article_conclusions.json").write_text(
            json.dumps({
                "articles": [
                    {"law": "cn_03_001", "article": 0, "suffix": 0, "currentSnapshot": True, "status": "sourceUnavailable"},
                    {"law": "cn_03_001", "article": 1, "suffix": 0, "currentSnapshot": True, "status": "complete"},
                    {"law": "cn_03_001", "article": 2, "suffix": 0, "currentSnapshot": True, "status": "partial"},
                    {"law": "cn_03_001", "article": 4, "suffix": 0, "currentSnapshot": True, "status": "sourceUnavailable"},
                    {"law": "cn_03_001", "article": 5, "suffix": 0, "currentSnapshot": False, "status": "complete"},
                    {"law": "cn_06_001", "article": 0, "suffix": 0, "currentSnapshot": True, "status": "complete"},
                ]
            }),
            encoding="utf-8",
        )

        # Layer 4 (Suspected Finding & Review):
        # - cn_03_001 art 1: reviewed_confirmed (constructiveLeave)
        # - cn_03_001 art 2: unproved in ledger, UPGRADED to proved_defect_candidate via data/defect_findings/ proof_links!
        # - cn_03_001 art 3: registered + tension candidate only (0 unproved ledger leads) -> deep_modeled_no_open_lead!
        # - cn_05_001 art 1: unproved ledger lead -> unproved_defect_lead
        # - cn_05_001 art 2: unmodeled + tension candidate -> unproved_defect_lead
        # - cn_05_001 art 3: new proved shard finding in data/defect_findings/ -> proved_defect_candidate
        results_dir = self.root / "results"
        results_dir.mkdir(parents=True)
        (results_dir / "unified_defects_ledger.json").write_text(
            json.dumps({
                "items": [
                    {
                        "id": "core_deep_audit:c1",
                        "primary_id": "c1",
                        "review_bucket": "confirmed",
                        "taxonomy": "constructiveLeave",
                        "law": "《甲法》",
                        "articles": [1],
                        "has_lean_proof": True,
                        "source_channels": ["core_deep_audit"],
                        "source_ids": ["c1"],
                    },
                    {
                        "id": "national_semantic_300:dismissed_fp_1",
                        "primary_id": "dismissed_fp_1",
                        "review_bucket": "resolved_false_positive",
                        "taxonomy": "falsePositive",
                        "law": "《甲法》",
                        "articles": [5],
                        "has_lean_proof": True,
                        "source_channels": ["national_semantic_300"],
                        "source_ids": ["dismissed_fp_1"],
                    },
                    {
                        "id": "national_semantic_300:c_other",
                        "primary_id": "c_other",
                        "review_bucket": "candidate_to_review",
                        "law": "中华人民共和国甲法",
                        "articles": [2],
                        "has_lean_proof": False,
                        "source_channels": ["national_semantic_300", "national_z3_300"],
                        "source_ids": [
                            {"channel": "national_semantic_300", "id": "c_other"},
                            {"channel": "national_z3_300", "id": "z2"},
                        ],
                    },
                    {
                        "id": "national_semantic_300:s1",
                        "primary_id": "s1",
                        "review_bucket": "candidate_to_review",
                        "law": "乙法",
                        "articles": [1],
                        "has_lean_proof": False,
                        "source_channels": ["national_semantic_300"],
                        "source_ids": ["s1"],
                    },
                ]
            }, ensure_ascii=False),
            encoding="utf-8",
        )

        df_dir = self.root / "data/defect_findings"
        df_dir.mkdir(parents=True)
        (df_dir / "cn_05_001.json").write_text(
            json.dumps({
                "schema": "cnlaw.defect_findings_shard.v1",
                "proof_links": [
                    {
                        "target_channel": "national_z3_300",
                        "target_id": "z2",
                        "lean_file": "CnLaw/Semantics/CivilCommercial/Alpha.lean",
                        "lean_theorems": ["Alpha.t2"],
                    }
                ],
                "findings": [
                    {
                        "id": "eco_art3_cliff",
                        "law_id": "cn_05_001",
                        "articles": ["3"],
                        "lean_file": "CnLaw/Semantics/CivilCommercial/Alpha.lean",
                        "lean_theorems": ["Alpha.t3"],
                    }
                ],
            }, ensure_ascii=False),
            encoding="utf-8",
        )

        norms_dir = self.root / "results/national_300_norms"
        norms_dir.mkdir(parents=True)
        (norms_dir / "norm_tension_candidates.jsonl").write_text(
            json.dumps({"law_id": "cn_03_001", "norm_a": {"article": "3"}, "norm_b": {"article": "3"}}) + "\n"
            + json.dumps({"law_id": "cn_05_001", "norm_a": {"article": "2"}, "norm_b": {"article": "2"}}) + "\n",
            encoding="utf-8",
        )
        (norms_dir / "numeric_penalty_catalog.jsonl").write_text(
            json.dumps({"law_id": "cn_03_001", "article": "1", "amt": "十万元"}) + "\n",
            encoding="utf-8",
        )

    def test_four_layer_classification_and_rule_profiles(self) -> None:
        matrix = acm.build_coverage_matrix(self.root)
        nat = matrix["national"]
        self.assertEqual(nat["total_laws"], 3)
        self.assertEqual(nat["total_live_articles"], 9)
        # Only cn_03_001 (5 articles) is onboarded; partial excerpt on cn_05_001 is rejected fail-closed
        self.assertEqual(nat["corpus"]["onboarded_laws"], 1)
        self.assertEqual(nat["corpus"]["onboarded"], 5)
        self.assertEqual(nat["corpus"]["needs_mirror_onboard"], 4)

        civ = {r["article"]: r for r in matrix["articles_by_law"]["cn_03_001"]}
        self.assertEqual(civ["1"]["rule_profile"], "hard_computable")
        self.assertEqual(civ["1"]["numeric_penalty_rule_count"], 1)
        self.assertEqual(civ["1"]["normverify_status"], "complete")
        self.assertEqual(civ["1"]["defect_audit_status"], "reviewed_confirmed")
        self.assertEqual(civ["1"]["confirmed_taxonomies"], ["constructiveLeave"])
        self.assertEqual(
            nat["defect_audit"]["confirmed_ledger_entries"],
            {"total": 1, "by_taxonomy": {"legislativeDefect": 0, "interpretiveGap": 0, "constructiveLeave": 1}},
        )
        self.assertEqual(nat["defect_audit"]["dismissed_false_positive_entries"], 1)

        self.assertEqual(civ["2"]["rule_profile"], "computable_with_discretion")
        self.assertEqual(civ["2"]["discretionary_markers"], ["discretionaryMay"])
        self.assertEqual(civ["2"]["normverify_status"], "partial")
        # Upgraded from unproved z2 to proved_defect_candidate via proof_links!
        self.assertEqual(civ["2"]["defect_audit_status"], "proved_defect_candidate")

        # Registered deep model with 0 open ledger leads refutes raw bigram tension
        self.assertEqual(civ["3"]["deep_semantic_status"], "registered")
        self.assertEqual(civ["3"]["defect_audit_status"], "deep_modeled_no_open_lead")

        self.assertEqual(civ["4"]["deep_semantic_status"], "modeled_unregistered")
        self.assertEqual(civ["4"]["normverify_status"], "sourceUnavailable")
        self.assertEqual(civ["4"]["defect_audit_status"], "unscreened_by_deep_model")

        self.assertEqual(civ["5"]["rule_profile"], "declaratory_or_discretionary")
        self.assertEqual(civ["5"]["normverify_status"], "unverified")
        # Dismissed falsePositive on Art. 5 must NOT count as confirmed, proved, or open lead!
        self.assertEqual(civ["5"]["defect_audit_status"], "unscreened_by_deep_model")
        self.assertEqual(civ["5"]["dismissed_false_positive_ids"], ["national_semantic_300:dismissed_fp_1"])

        eco = {r["article"]: r for r in matrix["articles_by_law"]["cn_05_001"]}
        self.assertEqual(eco["1"]["defect_audit_status"], "unproved_defect_lead")
        self.assertIn("national_semantic_300:s1", eco["1"]["open_defect_lead_ids"])
        self.assertEqual(eco["2"]["defect_audit_status"], "unproved_defect_lead")
        self.assertEqual(eco["3"]["defect_audit_status"], "proved_defect_candidate")

        soc = {r["article"]: r for r in matrix["articles_by_law"]["cn_06_001"]}
        self.assertEqual(soc["body"]["normverify_status"], "complete")

    def test_tampered_or_unhashed_national_source_shard_rejected_fail_closed(self) -> None:
        full_md = self.root / "corpus/national/cn_03_001/full.md"
        orig = full_md.read_bytes()
        # Tamper 1 byte -> SHA-256 mismatch -> must NOT be marked onboarded
        full_md.write_bytes(orig + b" ")
        tampered = acm.build_coverage_matrix(self.root)
        self.assertEqual(tampered["national"]["corpus"]["onboarded_laws"], 0)

        # Restore bytes, remove sha256 pin -> unhashed shard -> must NOT be marked onboarded
        full_md.write_bytes(orig)
        (self.root / "corpus/national/cn_03_001/source.json").write_text(
            json.dumps({"sources": [{"law_id": "cn_03_001", "kind": "consolidated_edition", "file": "full.md"}]}),
            encoding="utf-8",
        )
        unhashed = acm.build_coverage_matrix(self.root)
        self.assertEqual(unhashed["national"]["corpus"]["onboarded_laws"], 0)

    def test_per_article_dir_national_source_shard_with_id_alias_onboards_cleanly(self) -> None:
        from corpus_checksums import article_directory_digest

        art_dir = self.root / "corpus/national/cn_05_001/articles"
        art_dir.mkdir(parents=True)
        files_sha: dict[str, str] = {}
        for idx, cn_num in ((1, "一"), (2, "二"), (3, "三")):
            fname = f"第00{idx}条.md"
            raw = f"# 第{cn_num}条\n\n第{cn_num}条正文。\n".encode("utf-8")
            (art_dir / fname).write_bytes(raw)
            files_sha[fname] = hashlib.sha256(raw).hexdigest()
        readme_raw = "# 目录\n".encode("utf-8")
        (art_dir / "README.md").write_bytes(readme_raw)
        files_sha["README.md"] = hashlib.sha256(readme_raw).hexdigest()

        dir_sha = article_directory_digest(files_sha)
        (self.root / "corpus/national/cn_05_001/source.json").write_text(
            json.dumps({
                "sources": [{
                    "id": "cn_05_001",
                    "kind": "consolidated_edition",
                    "format": "per_article_dir",
                    "local_file": "articles",
                    "files_sha256": files_sha,
                    "sha256": dir_sha,
                }]
            }, ensure_ascii=False),
            encoding="utf-8",
        )
        matrix = acm.build_coverage_matrix(self.root)
        self.assertEqual(matrix["national"]["corpus"]["onboarded_laws"], 2)
        self.assertEqual(matrix["national"]["corpus"]["onboarded"], 8)
        eco_rows = matrix["articles_by_law"]["cn_05_001"]
        self.assertTrue(all(r["corpus_status"] == "onboarded" for r in eco_rows))

    def test_swarm_plan_lpt_weights_focus_and_zero_collision(self) -> None:
        matrix = acm.build_coverage_matrix(self.root)
        # Weights:
        # cn_05_001: uncovered=3, unproved_leads=2 -> weight = 3 + 3*2 = 9
        # cn_03_001: uncovered=2, unproved_leads=0 -> weight = 2 + 0 = 2
        # cn_06_001: uncovered=1, unproved_leads=0 -> weight = 1 + 0 = 1
        plan = acm.build_swarm_plan(matrix, workers=2, focus="all")
        self.assertTrue(plan["zero_collision_verified"])
        self.assertEqual(plan["total_work_weight"], 12)
        w1, w2 = plan["workers"]
        self.assertEqual(w1["law_ids"], ["cn_05_001"])
        self.assertEqual(w1["total_weight"], 9)
        self.assertEqual(w2["law_ids"], ["cn_03_001", "cn_06_001"])
        self.assertEqual(w2["total_weight"], 3)
        self.assertTrue(set(w1["owned_paths"]).isdisjoint(w2["owned_paths"]))

        defects_only = acm.build_swarm_plan(matrix, workers=2, focus="unproved-defects")
        self.assertEqual(defects_only["assigned_statutes_total"], 1)
        self.assertEqual(defects_only["workers"][0]["law_ids"], ["cn_05_001"])

        shard_plan = acm.build_swarm_plan(matrix, workers=2, shard=(2, 2))
        self.assertEqual(len(shard_plan["workers"]), 1)
        self.assertEqual(shard_plan["workers"][0]["worker_id"], 2)

    def test_cli_modes_and_argument_validation(self) -> None:
        with patch.object(acm, "ROOT", self.root):
            for argv in (
                ["--summary", "--json"],
                ["--law", "cn_03_001", "--json"],
                ["--swarm-plan", "--workers", "4", "--shard", "1/4", "--json"],
            ):
                buf = io.StringIO()
                with contextlib.redirect_stdout(buf):
                    acm.main(argv)
                parsed = json.loads(buf.getvalue())
                self.assertIsInstance(parsed, dict)

            for bad_argv in (
                ["--summary", "--law", "cn_03_001"],
                ["--workers", "4"],
                ["--swarm-plan", "--shard", "0/4"],
                ["--swarm-plan", "--shard", "5/4"],
                ["--swarm-plan", "--workers", "8", "--shard", "1/4"],
                ["--law", "cn_99_999"],
            ):
                with self.subTest(bad_argv=bad_argv), \
                        contextlib.redirect_stderr(io.StringIO()), \
                        self.assertRaises(SystemExit):
                    acm.main(bad_argv)


class LiveRepositoryMatrixTests(unittest.TestCase):
    def test_live_300_law_matrix_invariants_and_24_way_zero_collision(self) -> None:
        t0, cpu0 = time.perf_counter(), time.process_time()
        matrix = acm.build_coverage_matrix(ROOT)
        cpu_elapsed = time.process_time() - cpu0
        elapsed = time.perf_counter() - t0
        # Fast pure-Python CPU budget (~2.3s normal, <10s CPU / <45s wall ceiling under 4-worker parallel CI load)
        self.assertLess(cpu_elapsed, 10.0, f"build_coverage_matrix CPU time {cpu_elapsed:.2f}s")
        self.assertLess(elapsed, 45.0, f"build_coverage_matrix wall time {elapsed:.2f}s")

        nat = matrix["national"]
        self.assertEqual(nat["total_laws"], 300)
        tot = nat["total_live_articles"]
        self.assertGreaterEqual(tot, 23250)
        self.assertEqual(len(matrix["departments"]), 9)
        self.assertEqual(len(matrix["statutes"]), 300)

        # Every layer must partition 100% of live articles with zero loss or double counting
        self.assertEqual(
            nat["corpus"]["onboarded"] + nat["corpus"]["needs_mirror_onboard"],
            tot,
        )
        self.assertEqual(
            nat["deep_semantics"]["registered"]
            + nat["deep_semantics"]["modeled_unregistered"]
            + nat["deep_semantics"]["unmodeled"],
            tot,
        )
        self.assertEqual(
            sum(nat["normverify"].values()),
            tot,
        )
        dfa = nat["defect_audit"]
        self.assertNotIn("confirmed_defect", dfa)
        self.assertEqual(
            dfa["reviewed_confirmed"]
            + dfa["proved_defect_candidate"]
            + dfa["unproved_defect_lead"]
            + dfa["deep_modeled_no_open_lead"]
            + dfa["unscreened_by_deep_model"],
            tot,
        )
        self.assertEqual(
            dfa["unproved_ledger_lead_articles"] + dfa["unproved_tension_only_articles"],
            dfa["open_defect_lead_articles"],
        )
        self.assertGreaterEqual(dfa["open_defect_lead_articles"], dfa["unproved_defect_lead"])

        # Finding 4 verification: separate review confirmation status from 3-way normative taxonomy
        # AND separate ledger entry counts (16 = 4 + 7 + 5) from involved article counts (25 = 10 / 9 / 8).
        self.assertEqual(
            dfa["confirmed_ledger_entries"],
            {
                "total": 16,
                "by_taxonomy": {
                    "legislativeDefect": 4,
                    "interpretiveGap": 7,
                    "constructiveLeave": 5,
                },
            },
        )
        self.assertEqual(dfa["reviewed_confirmed"], 25)
        self.assertEqual(
            dfa["confirmed_articles_by_taxonomy"],
            {
                "legislativeDefect": 10,
                "interpretiveGap": 9,
                "constructiveLeave": 8,
            },
        )
        by_law = {row["law_id"]: row for row in matrix["statutes"]}
        bankruptcy = by_law["cn_03_020"]
        self.assertEqual(
            bankruptcy["confirmed_ledger_entries"],
            {
                "total": 3,
                "by_taxonomy": {
                    "legislativeDefect": 0,
                    "interpretiveGap": 2,
                    "constructiveLeave": 1,
                },
            },
        )
        self.assertEqual(bankruptcy["reviewed_confirmed_articles"], 4)
        self.assertEqual(
            bankruptcy["confirmed_articles_by_taxonomy"],
            {
                "legislativeDefect": 0,
                "interpretiveGap": 2,
                "constructiveLeave": 2,
            },
        )
        bankruptcy_arts = {r["article"]: r for r in matrix["articles_by_law"]["cn_03_020"]}
        for art_no in ("31", "32"):
            self.assertEqual(bankruptcy_arts[art_no]["defect_audit_status"], "reviewed_confirmed")
            self.assertEqual(bankruptcy_arts[art_no]["confirmed_taxonomies"], ["constructiveLeave"])
            self.assertEqual(
                bankruptcy_arts[art_no]["confirmed_by_taxonomy"],
                {"constructiveLeave": ["core_deep_audit:58844d14a402"]},
            )

        # Finding 3 verification: Grassland Law (cn_07_003) Art. 67 carries BOTH proved d80f5c5b3bc3
        # and unproved 82b79eabe08c; open-lead article count must be 1 and --focus unproved-defects must select cn_07_003!
        grassland = by_law["cn_07_003"]
        self.assertEqual(grassland["unproved_defect_leads"], 1)
        self.assertEqual(grassland["unproved_ledger_leads"], 1)
        grassland_arts = {r["article"]: r for r in matrix["articles_by_law"]["cn_07_003"]}
        art67 = grassland_arts["67"]
        self.assertEqual(art67["defect_audit_status"], "proved_defect_candidate")
        self.assertTrue(art67["has_open_defect_lead"])
        self.assertIn("national_semantic_300:d80f5c5b3bc3", art67["proved_defect_ids"])
        self.assertIn("national_semantic_300:82b79eabe08c", art67["unproved_ledger_lead_ids"])
        unproved_plan = acm.build_swarm_plan(matrix, workers=24, focus="unproved-defects")
        unproved_plan_laws = {lid for w in unproved_plan["workers"] for lid in w["law_ids"]}
        self.assertIn("cn_07_003", unproved_plan_laws)

        # 24-way Swarm partition must assign disjoint statutes & exclusive file paths
        plan = acm.build_swarm_plan(matrix, workers=24, focus="all")
        self.assertTrue(plan["zero_collision_verified"])
        self.assertEqual(len(plan["workers"]), 24)
        all_laws = [lid for w in plan["workers"] for lid in w["law_ids"]]
        all_paths = [p for w in plan["workers"] for p in w["owned_paths"]]
        self.assertEqual(len(all_laws), len(set(all_laws)))
        self.assertEqual(len(all_paths), len(set(all_paths)))


if __name__ == "__main__":
    unittest.main()
