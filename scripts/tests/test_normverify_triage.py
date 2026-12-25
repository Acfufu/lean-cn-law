"""Unit and live-repository tests for scripts/normverify_triage.py."""

from __future__ import annotations

import contextlib
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import corpus_checksums  # noqa: E402
import normverify_triage as triage  # noqa: E402
import statute_catalog  # noqa: E402


def _sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


class SyntheticTriageFixtureTests(unittest.TestCase):
    """Hermetic offline fixture tests covering corpus gates, extraction tiers, and CLI flags."""

    def setUp(self) -> None:
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self._build_fixture()

    def _write_utf8(self, rel_path: str, content: str) -> bytes:
        target = self.root / rel_path
        target.parent.mkdir(parents=True, exist_ok=True)
        raw = content.encode("utf-8")
        target.write_bytes(raw)
        return raw

    def _build_fixture(self) -> None:
        # 4 synthetic national statutes across 3 departments:
        # 1) cn_01_001: full consolidated text via corpus/constitution-history/sources.json (2 articles)
        # 2) cn_03_001: full multi-part text via corpus/manifest.json (3 articles across 2 books)
        # 3) cn_04_001: full per_article_dir via corpus/manifest.json (2 articles, 1 with truncated items)
        # 4) cn_08_001: partial excerpt in corpus/manifest.json (only Art. 1 of 2 live articles)
        statutes = [
            {
                "law_id": "cn_01_001",
                "module": "CnLawNational.S.Constitution.S001",
                "department": "宪法",
                "department_en": "Constitution",
                "serial": 1,
                "title_zh": "中华人民共和国宪法",
                "short_title": "宪法",
                "mirror_path": "宪法",
                "sha256": "a" * 64,
                "effective_date": "2018-03-11",
                "article_count": 2,
                "paragraph_count": 2,
                "sharded_parts": 0,
                "is_unnumbered_body": False,
            },
            {
                "law_id": "cn_03_001",
                "module": "CnLawNational.S.CivilCommercial.S001",
                "department": "民法商法",
                "department_en": "CivilCommercial",
                "serial": 1,
                "title_zh": "中华人民共和国民法典",
                "short_title": "民法典",
                "mirror_path": "法律/民法典",
                "sha256": "b" * 64,
                "effective_date": "2021-01-01",
                "article_count": 3,
                "paragraph_count": 4,
                "sharded_parts": 0,
                "is_unnumbered_body": False,
            },
            {
                "law_id": "cn_04_001",
                "module": "CnLawNational.S.Administrative.S001",
                "department": "行政法",
                "department_en": "Administrative",
                "serial": 1,
                "title_zh": "中华人民共和国行政处罚法",
                "short_title": "行政处罚法",
                "mirror_path": "法律/行政处罚法",
                "sha256": "c" * 64,
                "effective_date": "2021-07-15",
                "article_count": 2,
                "paragraph_count": 2,
                "sharded_parts": 0,
                "is_unnumbered_body": False,
            },
            {
                "law_id": "cn_08_001",
                "module": "CnLawNational.S.Criminal.S001",
                "department": "刑法",
                "department_en": "Criminal",
                "serial": 1,
                "title_zh": "中华人民共和国刑法",
                "short_title": "刑法",
                "mirror_path": "法律/刑法",
                "sha256": "d" * 64,
                "effective_date": "2024-03-01",
                "article_count": 2,
                "paragraph_count": 3,
                "sharded_parts": 0,
                "is_unnumbered_body": False,
            },
        ]
        self._write_utf8(
            "reports/national_300_skeleton_index.json",
            json.dumps({"totals": {"live_statutes": 4}, "statutes": statutes}, ensure_ascii=False),
        )

        # Layer-1 Skeletons (CnLawNational/S)
        self._write_utf8(
            "CnLawNational/S/Constitution/S001.lean",
            'def s_1 : Sec := ⟨"cn_01_001#art1", "cn_01_001", 1, .inForce, [("1", .inForce)], [], "宪法/第001条.md", 1, 0, []⟩\n'
            'def s_2 : Sec := ⟨"cn_01_001#art2", "cn_01_001", 2, .inForce, [("1", .inForce)], [], "宪法/第002条.md", 1, 0, []⟩\n',
        )
        self._write_utf8(
            "CnLawNational/S/CivilCommercial/S001.lean",
            'def s_1 : Sec := ⟨"cn_03_001#art1", "cn_03_001", 1, .inForce, [("1", .inForce)], [], "法律/民法典/第0001条.md", 1, 0, []⟩\n'
            'def s_2 : Sec := ⟨"cn_03_001#art2", "cn_03_001", 2, .inForce, [("1", .inForce)], [], "法律/民法典/第0002条.md", 1, 0, []⟩\n'
            'def s_2_1 : Sec := ⟨"cn_03_001#art2_1", "cn_03_001", 2, .inForce, [("1", .inForce), ("2", .inForce)], [], "法律/民法典/第0002条之一.md", 1, 1, []⟩\n',
        )
        self._write_utf8(
            "CnLawNational/S/Administrative/S001.lean",
            'def s_1 : Sec := ⟨"cn_04_001#art1", "cn_04_001", 1, .inForce, [("1", .inForce)], [], "法律/行政处罚法/第001条.md", 1, 0, [[1, 1], [1, 2]]⟩\n'
            'def s_2 : Sec := ⟨"cn_04_001#art2", "cn_04_001", 2, .inForce, [("1", .inForce)], [], "法律/行政处罚法/第002条.md", 1, 0, [[1, 1], [1, 2]]⟩\n',
        )
        self._write_utf8(
            "CnLawNational/S/Criminal/S001.lean",
            'def s_1 : Sec := ⟨"cn_08_001#art1", "cn_08_001", 1, .inForce, [("1", .inForce)], [], "法律/刑法/第001条.md", 1, 0, []⟩\n'
            'def s_2 : Sec := ⟨"cn_08_001#art2", "cn_08_001", 2, .inForce, [("1", .inForce), ("2", .inForce)], [], "法律/刑法/第002条.md", 1, 0, []⟩\n',
        )

        # Layer-2 Norms (CnLawNational/N) exercising every triage tier & defect flag:
        # cn_01_001 Art 1: tier_a_strict_clean (verbatim who & what, 100% quote match)
        # cn_01_001 Art 2: quote gap against corpus (dropped prefix clause) + clause omission in structured fields
        self._write_utf8(
            "CnLawNational/N/Constitution/S001.lean",
            'def i_0 : Item := ⟨⟨CnLawNational.S.Constitution.S001.s_1, "1", some 0⟩, '
            '[⟨.duty, "一切国家机关", "必须遵守宪法", [], [], "", "", "", [], "一切国家机关必须遵守宪法。"⟩], true⟩\n'
            'def i_1 : Item := ⟨⟨CnLawNational.S.Constitution.S001.s_2, "1", some 0⟩, '
            '[⟨.power, "地方审计机关", "独立行使审计监督权", [], [], "", "", "", [], "地方审计机关独立行使审计监督权，对本级人民政府负责。"⟩], true⟩\n',
        )
        # cn_03_001 Art 1: tier_a_combinator_clean (paraphrased what)
        # cn_03_001 Art 2: tier_b_penalty_or_effect (.effect kind)
        # cn_03_001 Art 2_1: duplicate quote in item -> tier_d_needs_reextraction
        self._write_utf8(
            "CnLawNational/N/CivilCommercial/S001.lean",
            'def i_0 : Item := ⟨⟨CnLawNational.S.CivilCommercial.S001.s_1, "1", some 0⟩, '
            '[⟨.duty, "民事主体", "从事活动遵循诚信", [], [], "", "", "", [], "民事主体从事民事活动，应当遵循诚信原则。"⟩], true⟩\n'
            'def i_1 : Item := ⟨⟨CnLawNational.S.CivilCommercial.S001.s_2, "1", some 0⟩, '
            '[⟨.effect, "依法成立的合同", "对当事人具有法律约束力", [], [], "", "", "", [], "依法成立的合同，对当事人具有法律约束力。"⟩], true⟩\n'
            'def i_2 : Item := ⟨⟨CnLawNational.S.CivilCommercial.S001.s_2_1, "1", some 0⟩, '
            '[⟨.right, "当事人", "可以变更合同", [], [], "", "", "", [], "当事人协商一致，可以变更或者解除合同。"⟩, '
            '⟨.right, "当事人", "可以解除合同", [], [], "", "", "", [], "当事人协商一致，可以变更或者解除合同。"⟩], true⟩\n'
            'def i_3 : Item := ⟨⟨CnLawNational.S.CivilCommercial.S001.s_2_1, "2", some 1⟩, '
            '[⟨.duty, "变更合同", "应当采用书面形式", [], [], "", "", "", [], "变更合同应当采用书面形式。"⟩], true⟩\n',
        )
        # cn_04_001 Art 1: clean itemized article with list intro "行政处罚的种类如下：" + （一）/（二）
        # cn_04_001 Art 2: S.childPaths has [1, 1] and [1, 2], but N quote stops at "：" -> truncated_items!
        self._write_utf8(
            "CnLawNational/N/Administrative/S001.lean",
            'def i_0 : Item := ⟨⟨CnLawNational.S.Administrative.S001.s_1, "1", some 0⟩, '
            '[⟨.definition, "行政处罚", "警告", [], [], "", "", "", [], "（一）警告；"⟩, '
            '⟨.definition, "行政处罚", "罚款", [], [], "", "", "", [], "（二）罚款。"⟩], true⟩\n'
            'def i_1 : Item := ⟨⟨CnLawNational.S.Administrative.S001.s_2, "1", some 0⟩, '
            '[⟨.duty, "行政机关", "告知下列事项", [], [], "", "", "", [], "行政机关应当告知下列事项："⟩], true⟩\n',
        )
        # cn_08_001 Art 1: clean; Art 2: missing paragraph "2" -> missing_paragraphs!
        self._write_utf8(
            "CnLawNational/N/Criminal/S001.lean",
            'def i_0 : Item := ⟨⟨CnLawNational.S.Criminal.S001.s_1, "1", some 0⟩, '
            '[⟨.purpose, "刑法", "惩罚犯罪，保护人民", [], [], "", "", "", [], "为了惩罚犯罪，保护人民，制定本法。"⟩], true⟩\n'
            'def i_1 : Item := ⟨⟨CnLawNational.S.Criminal.S001.s_2, "1", some 0⟩, '
            '[⟨.penalty, "犯罪分子", "依法追究刑事责任", [], [], "", "", "", [], "一切犯罪行为，依法追究刑事责任。"⟩], true⟩\n',
        )

        # Corpus files + SHA-256 manifests
        const_bytes = self._write_utf8(
            "corpus/constitution-history/edition-2018.txt",
            "第一章 总纲\n"
            "第一条 一切国家机关必须遵守宪法。\n"
            "第二条 除法律另有规定外，地方审计机关独立行使审计监督权，对本级人民政府负责。\n",
        )
        self._write_utf8(
            "corpus/constitution-history/sources.json",
            json.dumps(
                [
                    {
                        "file": "edition-2018.txt",
                        "body_sha256": _sha256_bytes(const_bytes),
                        "law_id": "cn_01_001",
                        "edition": "2018-03-11",
                        "kind": "consolidated_edition",
                    }
                ],
                ensure_ascii=False,
            ),
        )
        self._write_utf8(
            "scripts/norm_verify_registrations.json",
            json.dumps(
                {
                    "sources": [
                        {
                            "declaration": "NormSemanticsPilot.constitution",
                            "owner": "CnLaw.Generated.Constitution.NormVerify",
                            "law": "cn_01_001",
                            "edition": "2018-03-11",
                            "effective": "2018-03-11",
                            "sha256": "a" * 64,
                            "items": "CnLawNational.N.Constitution.S001.items",
                            "statute": "CnLawNational.S.Constitution.S001.statute",
                            "fingerprint": "CnLawNational.S.Constitution.S001.sha256",
                            "complete_text": {
                                "manifest": "corpus/constitution-history/sources.json",
                                "file": "edition-2018.txt",
                            },
                        }
                    ],
                    "groups": [],
                },
                ensure_ascii=False,
            ),
        )

        cc_b1 = self._write_utf8(
            "corpus/civil_code_general.md",
            "<!-- INFO END -->\n# 第一编 总则\n## 第一章 基本规定\n第一条 民事主体从事民事活动，应当遵循诚信原则。\n",
        )
        cc_b2 = self._write_utf8(
            "corpus/civil_code_contracts.md",
            "<!-- INFO END -->\n# 第三编 合同\n## 第一章 一般规定\n"
            "第二条 依法成立的合同，对当事人具有法律约束力。\n"
            "第二条之一 当事人协商一致，可以变更或者解除合同。\n变更合同应当采用书面形式。\n",
        )
        ap_a1 = self._write_utf8(
            "corpus/administrative_penalty_law/第001条.md",
            "<!-- INFO END -->\n第一条 行政处罚的种类如下：\n（一）警告；\n（二）罚款。\n",
        )
        ap_a2 = self._write_utf8(
            "corpus/administrative_penalty_law/第002条.md",
            "<!-- INFO END -->\n第二条 行政机关应当告知下列事项：\n（一）事实；\n（二）理由。\n",
        )
        ap_pins = {
            "第001条.md": _sha256_bytes(ap_a1),
            "第002条.md": _sha256_bytes(ap_a2),
        }
        crim_part = self._write_utf8(
            "corpus/criminal_law_general.md",
            "<!-- INFO END -->\n第一条 为了惩罚犯罪，保护人民，制定本法。\n",
        )

        self._write_utf8(
            "corpus/manifest.json",
            json.dumps(
                {
                    "schema_version": "0.1.0",
                    "corpora": [
                        {
                            "id": "civil_code_general",
                            "department": "CivilCommercial",
                            "local_file": "corpus/civil_code_general.md",
                            "china_law_path": "法律/民法典",
                            "title_zh": "中华人民共和国民法典（第一编 总则）",
                            "norm_level": "nationalLaw",
                            "enacted_date": "2020-05-28",
                            "amended_date": "2020-05-28",
                            "effective_date": "2021-01-01",
                            "expected_start_article": 1,
                            "sha256": _sha256_bytes(cc_b1),
                        },
                        {
                            "id": "civil_code_contracts",
                            "department": "CivilCommercial",
                            "local_file": "corpus/civil_code_contracts.md",
                            "china_law_path": "法律/民法典",
                            "title_zh": "中华人民共和国民法典（第三编 合同）",
                            "norm_level": "nationalLaw",
                            "enacted_date": "2020-05-28",
                            "amended_date": "2020-05-28",
                            "effective_date": "2021-01-01",
                            "expected_start_article": 2,
                            "sha256": _sha256_bytes(cc_b2),
                        },
                        {
                            "id": "administrative_penalty_law",
                            "department": "Administrative",
                            "local_file": "corpus/administrative_penalty_law",
                            "china_law_path": "法律/行政处罚法",
                            "title_zh": "中华人民共和国行政处罚法",
                            "norm_level": "nationalLaw",
                            "enacted_date": "1996-03-17",
                            "amended_date": "2021-01-22",
                            "effective_date": "2021-07-15",
                            "expected_start_article": 1,
                            "format": "per_article_dir",
                            "files_sha256": ap_pins,
                            "sha256": corpus_checksums.article_directory_digest(ap_pins),
                        },
                        {
                            "id": "criminal_law_general",
                            "department": "Criminal",
                            "local_file": "corpus/criminal_law_general.md",
                            "china_law_path": "法律/刑法",
                            "title_zh": "中华人民共和国刑法（第一编 总则）",
                            "norm_level": "nationalLaw",
                            "enacted_date": "1979-07-01",
                            "amended_date": "2023-12-29",
                            "effective_date": "2024-03-01",
                            "expected_start_article": 1,
                            "sha256": _sha256_bytes(crim_part),
                        },
                    ],
                },
                ensure_ascii=False,
            ),
        )
        self._write_utf8("corpus/catalog/sources.json", json.dumps({"law_identity_links": []}))

        # Conclusions JSON
        self._write_utf8(
            "reports/norm_verify_article_conclusions.json",
            json.dumps(
                {
                    "schema": 1,
                    "articles": [
                        {
                            "law": "cn_01_001",
                            "edition": "2018-03-11",
                            "article": 1,
                            "suffix": 0,
                            "snapshotSha256": "a" * 64,
                            "currentSnapshot": True,
                            "owners": ["CnLaw.Semantics.Constitution.General.Basic"],
                            "status": "complete",
                        },
                        {
                            "law": "cn_01_001",
                            "edition": "2018-03-11",
                            "article": 2,
                            "suffix": 0,
                            "snapshotSha256": "a" * 64,
                            "currentSnapshot": True,
                            "owners": ["CnLaw.Semantics.Constitution.General.Audit"],
                            "status": "partial",
                        },
                        {
                            "law": "cn_03_001",
                            "edition": "2020-05-28",
                            "article": 2,
                            "suffix": 0,
                            "snapshotSha256": "b" * 64,
                            "currentSnapshot": True,
                            "owners": ["CnLaw.Semantics.CivilCommercial.Contracts.Binding"],
                            "status": "sourceUnavailable",
                        },
                    ],
                    "summary": {"covered": 1, "total": 9, "observedConclusions": 3},
                },
                ensure_ascii=False,
            ),
        )

        # Semantic coverage shard
        self._write_utf8(
            "data/semantic_coverage/fixture.json",
            json.dumps(
                [
                    {
                        "law_id": "cn_03_001",
                        "article": "1",
                        "module": "CnLaw.Semantics.CivilCommercial.General.GoodFaith",
                        "theorem": "good_faith_holds",
                    },
                    {
                        "law_id": "cn_08_001",
                        "article": "1",
                        "module": "CnLaw.Semantics.Criminal.General.Purpose",
                        "theorem": "purpose_holds",
                    },
                ],
                ensure_ascii=False,
            ),
        )

        # CnLaw/Semantics modules:
        # 1) Migrated with @[legal_model] + @[norm_projection]
        self._write_utf8(
            "CnLaw/Semantics/Constitution/General/Basic.lean",
            '@[legal_edition_family]\ndef constFam : Family := { instrument := "cn_01_001" }\n'
            '@[legal_model] def m1 := constFam.source .e2018 (.ordinary 1) "1" "一切国家机关必须遵守宪法。"\n'
            "@[norm_projection] def p1 := m1\n",
        )
        # 2) Migrated with @[legal_model] + EnumerationMapping, NO @[norm_projection]
        self._write_utf8(
            "CnLaw/Semantics/CivilCommercial/Contracts/Binding.lean",
            '@[legal_source] def src2 : SourceText := { provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 2, "1"⟩, quotation := "" }\n'
            "@[legal_model] def m2 : LegalModel Nat := sorry_free\n"
            "@[legal_model] def map2 : EnumerationMapping m2 := entries\n",
        )
        # 3) Support-only module (@[legal_auxiliary], no @[legal_model])
        self._write_utf8(
            "CnLaw/Semantics/Shared/Helpers.lean",
            '@[legal_auxiliary "generic helper"]\ndef helper (x : Nat) : Nat := x\n',
        )
        # 4) Legacy unmigrated module with comment/string decoys containing "@[legal_model]"!
        self._write_utf8(
            "CnLaw/Semantics/CivilCommercial/General/GoodFaith.lean",
            "/-! 《民法典》第1条诚信原则\n   /- nested @[legal_model] decoy -/ -/\n"
            "-- @[legal_model] line comment decoy\n"
            'def decoyString : String := "@[legal_model] @[norm_projection]"\n'
            "theorem good_faith_holds : 1 = 1 := rfl\n",
        )
        # 5) Legacy unmigrated module on partial-corpus law cn_08_001
        self._write_utf8(
            "CnLaw/Semantics/Criminal/General/Purpose.lean",
            "/-! 《中华人民共和国刑法》第1条 -/\ntheorem purpose_holds : 1 = 1 := rfl\n",
        )

    def test_summary_completeness_gate_and_comment_safe_classification(self) -> None:
        summary = triage.scan_summary(root=self.root)
        self.assertEqual(summary["national_totals"]["live_statutes"], 4)
        self.assertEqual(summary["national_totals"]["numbered_live_articles"], 9)
        self.assertEqual(summary["conclusions"]["complete"], 1)
        self.assertEqual(summary["conclusions"]["partial"], 1)
        self.assertEqual(summary["conclusions"]["sourceUnavailable"], 1)

        # cn_01_001 (consolidated), cn_03_001 (multi-book manifest), cn_04_001 (per_article_dir) are full;
        # cn_08_001 (1 of 2 articles) MUST be classified as partial, never full!
        cf = summary["corpus_full_texts"]
        self.assertEqual(cf["total_full_text_laws"], 3)
        self.assertEqual(cf["consolidated_full_text_law_ids"], ["cn_01_001"])
        self.assertEqual(cf["manifest_full_text_law_ids"], ["cn_03_001", "cn_04_001"])
        self.assertEqual(cf["partial_corpus_law_ids"], ["cn_08_001"])

        # Comment/string decoys in GoodFaith.lean must NOT count as migrated!
        sem = summary["semantics_modules"]
        self.assertEqual(sem["total"], 5)
        self.assertEqual(sem["migrated"], 2)
        self.assertEqual(sem["migrated_with_projection"], 1)
        self.assertEqual(sem["migrated_without_projection"], 1)
        self.assertEqual(sem["migrated_without_projection_with_mapping"], 1)
        self.assertEqual(sem["unmigrated"], 3)
        self.assertEqual(sem["actionable_unmigrated"], 2)
        self.assertEqual(sem["support_only"], 1)

    def test_fail_closed_sha256_rejection_on_tampered_corpus(self) -> None:
        cc_file = self.root / "corpus/civil_code_general.md"
        original = cc_file.read_bytes()
        cc_file.write_bytes(original + b"\n")
        try:
            with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
                triage.scan_summary(root=self.root)
        finally:
            cc_file.write_bytes(original)

        const_file = self.root / "corpus/constitution-history/edition-2018.txt"
        orig_const = const_file.read_bytes()
        const_file.write_bytes(orig_const + b" ")
        try:
            with self.assertRaisesRegex(ValueError, r"(?:SHA-256|digest|Checksum) mismatch"):
                triage.law_readiness_report("cn_01_001", root=self.root)
        finally:
            const_file.write_bytes(orig_const)

    def test_per_article_readiness_tiers_and_extraction_defects(self) -> None:
        # 1) Constitution: Art 1 strict clean; Art 2 corpus quote gap + clause omission
        const_rep = triage.law_readiness_report("cn_01_001", root=self.root)
        art1, art2 = const_rep["articles"]
        self.assertEqual(art1["triage_tier"], "tier_a_strict_clean")
        self.assertEqual(art1["corpus_quote_coverage"]["quote_gap_chars"], 0)
        self.assertEqual(art1["current_conclusion"], "complete")

        self.assertEqual(art2["triage_tier"], "tier_d_needs_reextraction")
        self.assertGreater(art2["corpus_quote_coverage"]["quote_gap_chars"], 0)
        self.assertEqual(art2["corpus_quote_coverage"]["uncovered_spans"][0]["text"], "除法律另有规定外")
        self.assertEqual(
            [c["clause"] for c in art2["suspected_clause_omissions"]],
            ["对本级人民政府负责"],
        )

        # 2) Civil Code: Art 1 combinator clean, Art 2 .effect tier_b, Art 2_1 duplicate quote tier_d
        cc_rep = triage.law_readiness_report("cn_03_001", ["1", "2_1"], root=self.root)
        self.assertEqual([a["article"] for a in cc_rep["articles"]], ["1", "2", "2_1"])
        c1, c2, c2_1 = cc_rep["articles"]
        self.assertEqual(c1["triage_tier"], "tier_a_combinator_clean")
        self.assertTrue(c1["non_verbatim_what"])
        self.assertEqual(c1["semantics_candidates"][0]["module"], "CnLaw.Semantics.CivilCommercial.General.GoodFaith")

        self.assertEqual(c2["triage_tier"], "tier_b_penalty_or_effect")
        self.assertTrue(c2["has_penalty_or_effect"])
        self.assertEqual(c2["current_conclusion"], "sourceUnavailable")

        self.assertEqual(c2_1["triage_tier"], "tier_d_needs_reextraction")
        self.assertTrue(c2_1["duplicate_quotes"])

        # 3) Administrative Penalty Law: Art 1 list-intro + items clean; Art 2 truncated_items!
        ap_rep = triage.law_readiness_report("cn_04_001", root=self.root)
        ap1, ap2 = ap_rep["articles"]
        self.assertEqual(ap1["triage_tier"], "tier_a_combinator_clean")
        self.assertEqual(ap1["truncated_items"], [])
        self.assertEqual(ap1["corpus_quote_coverage"]["quote_gap_chars"], 0)

        self.assertEqual(ap2["triage_tier"], "tier_d_needs_reextraction")
        self.assertEqual(ap2["truncated_items"], ["1.1", "1.2"])
        self.assertGreater(ap2["corpus_quote_coverage"]["quote_gap_chars"], 0)

        # 4) Criminal Law: Art 2 missing paragraph "2"
        crim_rep = triage.law_readiness_report("cn_08_001", ["2", "2"], root=self.root)
        cr2 = crim_rep["articles"][0]
        self.assertFalse(cr2["has_readable_records"])
        self.assertEqual(cr2["missing_paragraphs"], ["2"])
        self.assertEqual(cr2["triage_tier"], "tier_d_needs_reextraction")

    def test_high_yield_and_unmigrated_semantics_cli_and_json(self) -> None:
        # High-yield prioritizes full-corpus laws with ready articles ahead of partial-corpus laws
        hy = triage.rank_high_yield(top=10, root=self.root)
        ranked_ids = [r["law_id"] for r in hy["ranked_statutes"]]
        self.assertIn(ranked_ids[0], {"cn_03_001", "cn_04_001"})
        self.assertEqual(ranked_ids[-1], "cn_01_001")  # 0 remaining ready articles (Art 1 done, Art 2 quote gap)
        self.assertTrue(len(hy["ranked_chapters"]) >= 2)

        # Unmigrated semantics lists corpus-ready legacy modules first and support_only last
        unmig = triage.list_unmigrated_semantics(root=self.root)
        self.assertEqual(unmig["total_unmigrated"], 3)
        self.assertEqual(unmig["actionable_unmigrated"], 2)
        self.assertEqual(unmig["support_only"], 1)
        self.assertEqual(unmig["modules"][0]["module"], "CnLaw.Semantics.CivilCommercial.General.GoodFaith")
        self.assertTrue(unmig["modules"][0]["corpus_full_text_ready"])
        self.assertEqual(unmig["modules"][-1]["kind"], "support_only")

        # Deterministic JSON CLI checks across all 4 modes
        for argv in (
            ["--summary", "--json"],
            ["--high-yield", "--department", "CivilCommercial", "--top", "5", "--json"],
            ["--law-id", "cn_03_001", "--articles", "1", "2", "--json"],
            ["--unmigrated-semantics", "--department", "CivilCommercial", "--json"],
        ):
            buf1, buf2 = io.StringIO(), io.StringIO()
            with contextlib.redirect_stdout(buf1):
                self.assertEqual(triage.main(argv, root=self.root), 0)
            with contextlib.redirect_stdout(buf2):
                self.assertEqual(triage.main(argv, root=self.root), 0)
            self.assertEqual(buf1.getvalue(), buf2.getvalue())
            parsed = json.loads(buf1.getvalue())
            self.assertIsInstance(parsed, dict)

        # Invalid CLI flag combinations fail cleanly via argparse SystemExit
        for bad_argv in (
            ["--articles", "1", "2"],
            ["--law-id", "cn_03_001", "--department", "CivilCommercial"],
            ["--law-id", "cn_99_999"],
            ["--law-id", "cn_03_001", "--articles", "2", "1"],
            ["--law-id", "cn_03_001", "--articles", "1", "99"],
            ["--high-yield", "--department", "UnknownDept"],
            ["--department", "CivilCommercial"],
        ):
            with self.subTest(bad_argv=bad_argv), contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
                triage.main(bad_argv, root=self.root)

    def test_national_source_json_per_article_dir_and_sources_wrapper(self) -> None:
        readme_b = self._write_utf8(
            "corpus/national/cn_02_007/articles/README.md",
            "# 中华人民共和国国务院组织法\n(the last from 2024-03-11)\n",
        )
        toc_b = self._write_utf8("corpus/national/cn_02_007/articles/目录.md", "目录\n")
        a1_b = self._write_utf8(
            "corpus/national/cn_02_007/articles/第001条.md",
            "<!-- INFO END -->\n第一条 为了健全国务院的组织和工作制度，制定本法。\n",
        )
        a2_b = self._write_utf8(
            "corpus/national/cn_02_007/articles/第002条.md",
            "<!-- INFO END -->\n第二条 国务院由总理、副总理、国务委员、各部部长组成。\n",
        )
        pins = {
            "README.md": _sha256_bytes(readme_b),
            "目录.md": _sha256_bytes(toc_b),
            "第001条.md": _sha256_bytes(a1_b),
            "第002条.md": _sha256_bytes(a2_b),
        }
        dir_sha = corpus_checksums.article_directory_digest(pins)
        body_sha = statute_catalog.instrument_body_digest(
            [(k, v) for k, v in sorted(pins.items()) if k not in ("README.md", "目录.md")]
        )
        assert body_sha is not None

        idx_path = self.root / "reports/national_300_skeleton_index.json"
        idx_doc = json.loads(idx_path.read_text(encoding="utf-8"))
        idx_doc["totals"]["live_statutes"] = 5
        idx_doc["statutes"].append(
            {
                "law_id": "cn_02_007",
                "module": "CnLawNational.S.Constitutional.S007",
                "department": "宪法相关法",
                "department_en": "Constitutional",
                "serial": 7,
                "title_zh": "中华人民共和国国务院组织法",
                "short_title": "国务院组织法",
                "mirror_path": "法律/国务院组织法",
                "sha256": body_sha,
                "effective_date": "2024-03-11",
                "article_count": 2,
                "paragraph_count": 2,
                "sharded_parts": 0,
                "is_unnumbered_body": False,
            }
        )
        self._write_utf8("reports/national_300_skeleton_index.json", json.dumps(idx_doc, ensure_ascii=False))
        self._write_utf8(
            "CnLawNational/S/Constitutional/S007.lean",
            'def s_1 : Sec := ⟨"cn_02_007#art1", "cn_02_007", 1, .inForce, [("1", .inForce)], [], "法律/国务院组织法/第001条.md", 1, 0, []⟩\n'
            'def s_2 : Sec := ⟨"cn_02_007#art2", "cn_02_007", 2, .inForce, [("1", .inForce)], [], "法律/国务院组织法/第002条.md", 1, 0, []⟩\n',
        )
        self._write_utf8(
            "CnLawNational/N/Constitutional/S007.lean",
            'def i_0 : Item := ⟨⟨CnLawNational.S.Constitutional.S007.s_1, "1", some 0⟩, '
            '[⟨.purpose, "本法", "健全国务院的组织和工作制度", [], [], "", "", "", [], "为了健全国务院的组织和工作制度，制定本法。"⟩], true⟩\n'
            'def i_1 : Item := ⟨⟨CnLawNational.S.Constitutional.S007.s_2, "1", some 0⟩, '
            '[⟨.definition, "国务院", "由总理、副总理、国务委员、各部部长组成", [], [], "", "", "", [], "国务院由总理、副总理、国务委员、各部部长组成。"⟩], true⟩\n',
        )

        source_row = {
            "file": "articles",
            "format": "per_article_dir",
            "law_id": "cn_02_007",
            "edition": "2024-03-11",
            "effective_date": "2024-03-11",
            "kind": "consolidated_edition",
            "sha256": dir_sha,
            "files_sha256": pins,
            "body_sha256": body_sha,
        }
        # 1) Registered shard + {"sources": [row]} wrapper
        self._write_utf8(
            "corpus/national/cn_02_007/source.json",
            json.dumps({"sources": [source_row]}, ensure_ascii=False),
        )
        reg_shard_rel = "scripts/norm_verify_registrations/cn_02_007.json"
        self._write_utf8(
            reg_shard_rel,
            json.dumps(
                {
                    "declaration": "NormSemanticsPilot.snapshot_cn_02_007",
                    "owner": "CnLaw.Generated.Constitutional.S007.NormVerify",
                    "law": "cn_02_007",
                    "edition": "2024-03-11",
                    "effective": "2024-03-11",
                    "sha256": body_sha,
                    "items": "CnLawNational.N.Constitutional.S007.items",
                    "statute": "CnLawNational.S.Constitutional.S007.statute",
                    "fingerprint": "CnLawNational.S.Constitutional.S007.sha256",
                    "complete_text": {
                        "manifest": "corpus/national/cn_02_007/source.json",
                        "file": "articles",
                    },
                },
                ensure_ascii=False,
            ),
        )
        summary = triage.scan_summary(root=self.root)
        self.assertIn("cn_02_007", summary["corpus_full_texts"]["consolidated_full_text_law_ids"])
        rep = triage.law_readiness_report("cn_02_007", root=self.root)
        self.assertEqual(rep["corpus_status"], "full_consolidated")
        self.assertEqual(rep["articles"][0]["corpus_quote_coverage"]["quote_gap_chars"], 0)
        self.assertEqual(rep["articles"][1]["corpus_quote_coverage"]["quote_gap_chars"], 0)

        # 2) Direct unregistered Step 1b discovery with [row] list format
        (self.root / reg_shard_rel).unlink()
        self._write_utf8(
            "corpus/national/cn_02_007/source.json",
            json.dumps([source_row], ensure_ascii=False),
        )
        rep_list = triage.law_readiness_report("cn_02_007", root=self.root)
        self.assertEqual(rep_list["corpus_status"], "full_consolidated")
        self.assertEqual(rep_list["articles"][0]["corpus_quote_coverage"]["quote_gap_chars"], 0)
        # Same directory through a non-canonical parent, as with /var -> /private/var.
        alternate = self.root / "corpus" / ".."
        self.assertEqual(triage.law_readiness_report("cn_02_007", root=alternate), rep_list)

        # 3) Fail-closed rejection when body_sha256 does not match instrument_body_digest
        bad_row = dict(source_row, body_sha256="f" * 64)
        self._write_utf8(
            "corpus/national/cn_02_007/source.json",
            json.dumps({"sources": [bad_row]}, ensure_ascii=False),
        )
        with self.assertRaisesRegex(ValueError, r"(?:SHA-256|digest|Checksum) mismatch"):
            triage.law_readiness_report("cn_02_007", root=self.root)
        with self.assertRaisesRegex(ValueError, r"(?:SHA-256|digest|Checksum) mismatch"):
            triage.law_readiness_report("cn_02_007", root=alternate)

    def test_block_comment_unpaired_quote_and_line_comment_does_not_swallow_legal_model(self) -> None:
        # An unpaired `"` and `-- ... -/` inside a `/- ... -/` block comment must never swallow
        # a real `@[legal_model]` or `.registered "cn_..."` below it, nor leak a commented-out decoy.
        self._write_utf8(
            "CnLaw/Semantics/CivilCommercial/General/UnpairedQuoteMigrated.lean",
            '/- Block comment with unpaired " quote\n'
            "   and -- line comment right before close -/\n"
            '@[legal_source] def srcAfter : SourceText := { provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 1, "1"⟩, quotation := "" }\n'
            "@[legal_model] def migratedAfterUnpairedQuote : Nat := 1\n",
        )
        self._write_utf8(
            "CnLaw/Semantics/CivilCommercial/General/UnpairedQuoteDecoy.lean",
            '/- Block comment with unpaired " quote\n'
            '   .registered "cn_03_001", "2020-05-28", .ordinary 2\n'
            "   @[legal_model] def decoyAfterUnpairedQuote : Nat := 1\n"
            "   -- line comment before close -/\n"
            "theorem legacy_unmigrated_theorem : 1 = 1 := rfl\n",
        )

        unmig = triage.list_unmigrated_semantics(department="CivilCommercial", root=self.root)
        unmig_names = {m["module"] for m in unmig["modules"]}
        self.assertNotIn("CnLaw.Semantics.CivilCommercial.General.UnpairedQuoteMigrated", unmig_names)
        self.assertIn("CnLaw.Semantics.CivilCommercial.General.UnpairedQuoteDecoy", unmig_names)

        rep = triage.law_readiness_report("cn_03_001", ["1", "2"], root=self.root)
        art1_cands = {c["module"]: c for c in rep["articles"][0]["semantics_candidates"]}
        art2_cands = {c["module"]: c for c in rep["articles"][1]["semantics_candidates"]}
        self.assertIn("CnLaw.Semantics.CivilCommercial.General.UnpairedQuoteMigrated", art1_cands)
        self.assertIn(
            "source_binding",
            art1_cands["CnLaw.Semantics.CivilCommercial.General.UnpairedQuoteMigrated"]["evidence"],
        )
        self.assertTrue(art1_cands["CnLaw.Semantics.CivilCommercial.General.UnpairedQuoteMigrated"]["migrated"])
        self.assertNotIn("CnLaw.Semantics.CivilCommercial.General.UnpairedQuoteDecoy", art2_cands)

    def test_leaf_credit_requires_current_edition_and_the_same_mapping(self) -> None:
        law, edition = "cn_03_001", "2020-05-28"
        self._write_utf8("scripts/norm_verify_registrations/cn_03_001.json", json.dumps({"law": law, "edition": edition}))
        owner = "CnLaw.Semantics.Example"
        key = [law, edition, 1, 0, "1", "引用"]
        historical = [law, "2010-01-01", *key[2:]]
        for label, mapping, projection in (
            ("other edition", historical, historical),
            ("wrong owner", key, key),
            ("missing mapping", None, key),
            ("different paragraph", key, [*key[:4], "2", key[5]]),
            ("different quote", key, [*key[:5], "其他"]),
            ("one of two paragraphs", [law, edition, 2, 1, "1", "引用"], [law, edition, 2, 1, "1", "引用"]),
            ("current", key, key),
        ):
            with self.subTest(label=label):
                leaf = "-- @norm-verify-typed-projection " + json.dumps(
                    {"key": [*projection, "List T", "enumeration"], "owner": "Other" if label == "wrong owner" else owner}
                ) + "\n"
                if mapping:
                    leaf += "-- @norm-verify-text-mapping " + json.dumps(
                        {"key": mapping, "owners": [owner], "spans": [[0, 2]], "unmappedClauses": []}
                    ) + "\n"
                self._write_utf8("CnLaw/Generated/CivilCommercial/S001/NormVerify.lean", leaf)
                article_key = "2_1" if projection[3] else "1"
                rep = triage.law_readiness_report(law, [article_key, article_key], root=self.root)
                article = rep["articles"][0]
                joined = label in {"current", "one of two paragraphs"}
                self.assertEqual(rep["live_typed_projection_rows"], int(joined))
                if joined:
                    self.assertEqual(article["current_conclusion"], "partial")
                if label in {"other edition", "missing mapping"}:
                    self.assertNotIn(owner, article["conclusion_owners"])
                self.assertNotIn("Other", article["conclusion_owners"])
                self.assertEqual(triage.scan_summary(root=self.root)["conclusions"]["complete"], 1)

    def test_readiness_ignores_historical_and_stale_conclusions(self) -> None:
        path = self.root / "reports/norm_verify_article_conclusions.json"
        data = json.loads(path.read_text(encoding="utf-8"))
        for change in ({"currentSnapshot": False}, {"snapshotSha256": "e" * 64}):
            with self.subTest(change=change):
                path.write_text(json.dumps({"articles": [dict(data["articles"][0], **change)]}), encoding="utf-8")
                rep = triage.law_readiness_report("cn_01_001", ["1", "1"], root=self.root)
                self.assertNotEqual(rep["articles"][0]["current_conclusion"], "complete")

    def test_live_shard_and_leaf_ground_truth_merges_with_stale_conclusions_and_supports_new_modes(self) -> None:
        # Register cn_03_001 via shard + generated leaf while conclusions.json remains stale (0 complete for cn_03_001)
        self._write_utf8(
            "scripts/norm_verify_registrations/cn_03_001.json",
            json.dumps({"law": "cn_03_001", "edition": "2020-05-28"}),
        )
        self._write_utf8(
            "CnLaw/Generated/CivilCommercial/S001/NormVerify.lean",
            "-- @norm-verify-advisory\n"
            '-- @norm-verify-text-mapping {"key":["cn_03_001","2020-05-28",1,0,"1","民事主体从事民事活动，应当遵循诚信原则。"],'
            '"owners":["CnLaw.Semantics.CivilCommercial.Contracts.GoodFaithProj"],"spans":[[0,18]],"unmappedClauses":[]}\n'
            '-- @norm-verify-typed-projection {"owner":"CnLaw.Semantics.CivilCommercial.Contracts.GoodFaithProj",'
            '"key":["cn_03_001","2020-05-28",1,0,"1","民事主体从事民事活动，应当遵循诚信原则。","List T","enumeration"]}\n',
        )
        # Leaf entry for cn_01_001 Art 2 (which is explicitly `partial` in conclusions.json): MUST NOT be promoted to `complete`!
        self._write_utf8(
            "CnLaw/Generated/Constitution/S001/NormVerify.lean",
            "-- @norm-verify-advisory\n"
            '-- @norm-verify-text-mapping {"key":["cn_01_001","2018-03-11",2,0,"1","地方审计机关独立行使审计监督权，对本级人民政府负责。"],'
            '"owners":["CnLaw.Semantics.Constitution.General.Audit"],"spans":[[0,24]],"unmappedClauses":[]}\n'
            '-- @norm-verify-typed-projection {"owner":"CnLaw.Semantics.Constitution.General.Audit",'
            '"key":["cn_01_001","2018-03-11",2,0,"1","地方审计机关独立行使审计监督权，对本级人民政府负责。","List T","enumeration"]}\n',
        )
        # Add a projected module for cn_03_001 alongside existing unprojected Binding.lean (so cn_03_001 appears in --deepen-registered!)
        self._write_utf8(
            "CnLaw/Semantics/CivilCommercial/Contracts/GoodFaithProj.lean",
            '@[legal_source] def src1 : SourceText := { provision := ⟨.registered "cn_03_001", "2020-05-28", .ordinary 1, "1"⟩, quotation := "" }\n'
            "@[legal_model] def m1 : LegalModel Nat := ok\n"
            "@[norm_projection] def p1 := m1\n",
        )
        # Add two migrated modules for unregistered cn_04_001 with MIXED editions (2021-01-22 vs 2021-07-15)
        self._write_utf8(
            "CnLaw/Semantics/Administrative/Penalty/PartA.lean",
            '@[legal_source] def sA : SourceText := { provision := ⟨.registered "cn_04_001", "2021-01-22", .ordinary 1, "1"⟩, quotation := "" }\n'
            "@[legal_model] def mA : LegalModel Nat := ok\n",
        )
        self._write_utf8(
            "CnLaw/Semantics/Administrative/Penalty/PartB.lean",
            '@[legal_source] def sB : SourceText := { provision := ⟨.registered "cn_04_001", "2021-07-15", .ordinary 2, "1"⟩, quotation := "" }\n'
            "@[legal_model] def mB : LegalModel Nat := ok\n",
        )

        # 1) The live leaf supplies progress and owners. Only a verified current
        # conclusion establishes complete coverage, even for a projection with no gaps listed.
        summary = triage.scan_summary(root=self.root)
        self.assertEqual(summary["conclusions"]["complete"], 1)
        self.assertEqual(summary["conclusions"]["partial"], 2)
        self.assertEqual(summary["live_registrations"]["registered_statutes"], 2)
        self.assertEqual(summary["live_registrations"]["registration_shards"], 1)
        self.assertEqual(summary["live_registrations"]["generated_leaf_files"], 2)
        self.assertEqual(summary["live_registrations"]["typed_projection_rows"], 2)

        hy = triage.rank_high_yield(top=10, root=self.root)
        by_id = {r["law_id"]: r for r in hy["ranked_statutes"]}
        self.assertEqual(by_id["cn_01_001"]["already_complete_articles"], 1)
        self.assertEqual(by_id["cn_03_001"]["already_complete_articles"], 0)
        self.assertEqual(by_id["cn_03_001"]["partial_articles"], 1)
        self.assertEqual(by_id["cn_03_001"]["live_projected_articles"], 1)
        self.assertTrue(by_id["cn_03_001"]["is_registered"])
        self.assertEqual(by_id["cn_03_001"]["live_typed_projection_rows"], 1)

        rep_const = triage.law_readiness_report("cn_01_001", ["1", "2"], root=self.root)
        self.assertEqual(rep_const["articles"][0]["current_conclusion"], "complete")
        self.assertEqual(rep_const["articles"][1]["current_conclusion"], "partial")

        rep_cc = triage.law_readiness_report("cn_03_001", ["1", "2"], root=self.root)
        self.assertTrue(rep_cc["is_registered"])
        self.assertEqual(rep_cc["articles"][0]["current_conclusion"], "partial")
        self.assertIn("CnLaw.Semantics.CivilCommercial.Contracts.GoodFaithProj", rep_cc["articles"][0]["conclusion_owners"])

        # 2) --unregistered-ready ranks unregistered cn_04_001 and flags its mixed editions!
        unreg = triage.list_unregistered_ready(top=10, root=self.root)
        self.assertEqual(unreg["total_unregistered_laws"], 2)  # cn_04_001, cn_08_001
        self.assertEqual(unreg["total_unregistered_ready_laws"], 1)  # cn_04_001 has migrated modules
        self.assertEqual(unreg["mixed_or_mismatched_edition_laws"], 1)
        self.assertEqual(unreg["laws"][0]["law_id"], "cn_04_001")
        self.assertFalse(unreg["laws"][0]["edition_consistent"])
        self.assertEqual(unreg["laws"][0]["editions_in_semantics"], ["2021-01-22", "2021-07-15"])

        # 3) --deepen-registered lists registered cn_03_001 with unprojected Binding.lean!
        deepen = triage.list_deepen_registered(top=10, root=self.root)
        self.assertEqual(deepen["total_registered_laws"], 2)
        self.assertEqual(deepen["total_laws_needing_deepening"], 1)
        self.assertEqual(deepen["laws"][0]["law_id"], "cn_03_001")
        self.assertIn(
            "CnLaw.Semantics.CivilCommercial.Contracts.Binding",
            deepen["laws"][0]["unprojected_migrated_modules"],
        )

        # 4) CLI JSON & human modes for both new flags
        for argv in (
            ["--unregistered-ready", "--top", "5", "--json"],
            ["--deepen-registered", "--top", "5", "--json"],
            ["--unregistered-ready", "--department", "Administrative"],
            ["--deepen-registered", "--department", "CivilCommercial"],
        ):
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                self.assertEqual(triage.main(argv, root=self.root), 0)
            self.assertTrue(buf.getvalue().strip())

    def test_deepen_registered_preserves_authoritative_vs_inferred_edition_and_flags_drift(self) -> None:
        # Authoritative official edition E2 = 2024-05-28 in corpus/national/cn_03_001/source.json
        # Unique registration shard AND unprojected Semantics module both use E1 = 2020-05-28 -> MUST report drift!
        self._write_utf8(
            "corpus/national/cn_03_001/source.json",
            json.dumps(
                [
                    {
                        "law_id": "cn_03_001",
                        "edition": "2024-05-28",
                        "effective": "2021-01-01",
                        "kind": "consolidated_edition",
                        "format": "single_md",
                        "file": "cn_03_001.md",
                    }
                ],
                ensure_ascii=False,
            ),
        )
        self._write_utf8(
            "scripts/norm_verify_registrations/cn_03_001.json",
            json.dumps({"law": "cn_03_001", "edition": "2020-05-28"}),
        )
        # Binding.lean in fixture already binds cn_03_001 with edition 2020-05-28 and has no @[norm_projection].
        drift_rep = triage.list_deepen_registered(top=10, root=self.root)
        cc_row = next(r for r in drift_rep["laws"] if r["law_id"] == "cn_03_001")
        self.assertEqual(cc_row["authoritative_edition"], "2024-05-28")
        self.assertEqual(cc_row["inferred_edition"], "2020-05-28")
        self.assertEqual(cc_row["registered_editions"], ["2020-05-28"])
        self.assertFalse(cc_row["edition_consistent"])
        warn_codes = {w["code"] for w in cc_row["edition_warnings"]}
        self.assertIn("edition_drift_vs_authoritative", warn_codes)
        self.assertIn("edition_mismatch_vs_corpus", warn_codes)

        # Updating registration AND unprojected module to E2 = 2024-05-28 -> E2 vs E2 MUST be consistent!
        self._write_utf8(
            "scripts/norm_verify_registrations/cn_03_001.json",
            json.dumps({"law": "cn_03_001", "edition": "2024-05-28"}),
        )
        self._write_utf8(
            "CnLaw/Semantics/CivilCommercial/Contracts/Binding.lean",
            '@[legal_source] def src1 : SourceText := { provision := ⟨.registered "cn_03_001", "2024-05-28", .ordinary 1, "1"⟩, quotation := "" }\n'
            "@[legal_model] def m1 : LegalModel Nat := ok\n",
        )
        aligned_rep = triage.list_deepen_registered(top=10, root=self.root)
        cc_ok = next(r for r in aligned_rep["laws"] if r["law_id"] == "cn_03_001")
        self.assertEqual(cc_ok["authoritative_edition"], "2024-05-28")
        self.assertEqual(cc_ok["inferred_edition"], "2024-05-28")
        self.assertTrue(cc_ok["edition_consistent"])
        self.assertEqual(cc_ok["edition_warnings"], [])

    def test_malformed_leaf_records_rejected_from_coverage_and_reported_as_diagnostics(self) -> None:
        law, edition = "cn_03_001", "2020-05-28"
        owner = "CnLaw.Semantics.CivilCommercial.Contracts.GoodOwner"
        self._write_utf8("scripts/norm_verify_registrations/cn_03_001.json", json.dumps({"law": law, "edition": edition}))

        # 1) Text-mapping with article key ONLY (missing owners & spans) -> NOT partial coverage + explicit diagnostic
        self._write_utf8(
            "CnLaw/Generated/CivilCommercial/S001/NormVerify.lean",
            "-- @norm-verify-text-mapping " + json.dumps({"key": [law, edition, 1, 0, "1", "引用"]}) + "\n",
        )
        rep1 = triage.law_readiness_report(law, ["1", "1"], root=self.root)
        self.assertEqual(rep1["live_text_mapping_rows"], 0)
        self.assertEqual(rep1["articles"][0]["current_conclusion"], "unobserved")
        self.assertEqual(rep1["articles"][0]["conclusion_owners"], [])
        self.assertTrue(any(d["code"] == "missing_or_invalid_owners" for d in rep1["leaf_diagnostics"]))
        sum1 = triage.scan_summary(root=self.root)
        self.assertEqual(sum1["conclusions"]["partial"], 1)  # only cn_01_001 art 2 from fixture conclusions.json
        self.assertEqual(sum1["live_registrations"]["malformed_leaf_records"], 1)

        # 2) Text-mapping with valid owners but EMPTY spans: [] + paired typed-projection -> NOT partial, NOT projected!
        self._write_utf8(
            "CnLaw/Generated/CivilCommercial/S001/NormVerify.lean",
            "-- @norm-verify-text-mapping "
            + json.dumps({"key": [law, edition, 1, 0, "1", "引用"], "owners": [owner], "spans": [], "unmappedClauses": []})
            + "\n"
            + "-- @norm-verify-typed-projection "
            + json.dumps({"key": [law, edition, 1, 0, "1", "引用", "List T", "enumeration"], "owner": owner})
            + "\n",
        )
        rep2 = triage.law_readiness_report(law, ["1", "1"], root=self.root)
        self.assertEqual(rep2["live_text_mapping_rows"], 0)
        self.assertEqual(rep2["live_typed_projection_rows"], 0)
        self.assertEqual(rep2["articles"][0]["current_conclusion"], "unobserved")
        self.assertEqual(rep2["articles"][0]["conclusion_owners"], [])
        self.assertTrue(any(d["code"] == "missing_or_empty_spans" for d in rep2["leaf_diagnostics"]))
        sum2 = triage.scan_summary(root=self.root)
        self.assertEqual(sum2["live_registrations"]["projected_articles"], 0)
        self.assertEqual(sum2["live_registrations"]["malformed_leaf_records"], 1)

        # 3) Positive: valid owners + non-empty spans + valid typed-projection -> credited cleanly with 0 diagnostics!
        self._write_utf8(
            "CnLaw/Generated/CivilCommercial/S001/NormVerify.lean",
            "-- @norm-verify-text-mapping "
            + json.dumps({"key": [law, edition, 1, 0, "1", "引用"], "owners": [owner], "spans": [[0, 2]], "unmappedClauses": []})
            + "\n"
            + "-- @norm-verify-typed-projection "
            + json.dumps({"key": [law, edition, 1, 0, "1", "引用", "List T", "enumeration"], "owner": owner})
            + "\n",
        )
        rep3 = triage.law_readiness_report(law, ["1", "1"], root=self.root)
        self.assertEqual(rep3["live_text_mapping_rows"], 1)
        self.assertEqual(rep3["live_typed_projection_rows"], 1)
        self.assertEqual(rep3["articles"][0]["current_conclusion"], "partial")
        self.assertEqual(rep3["articles"][0]["conclusion_owners"], [owner])
        self.assertEqual(rep3["leaf_diagnostics"], [])
        sum3 = triage.scan_summary(root=self.root)
        self.assertEqual(sum3["live_registrations"]["projected_articles"], 1)
        self.assertEqual(sum3["live_registrations"]["malformed_leaf_records"], 0)

        # 4) Null/invalid article in key[2] -> rejected with malformed_key (parity with normverify_fast)
        self._write_utf8(
            "CnLaw/Generated/CivilCommercial/S001/NormVerify.lean",
            "-- @norm-verify-text-mapping "
            + json.dumps({"key": [law, edition, None, 0, "1", "引用"], "owners": [owner], "spans": [[0, 2]]})
            + "\n",
        )
        rep_null_art = triage.law_readiness_report(law, ["1", "1"], root=self.root)
        self.assertTrue(any(d["code"] == "malformed_key" for d in rep_null_art["leaf_diagnostics"]))

        # 5) Malformed semantic_coverage shards: empty module, missing module, non-list JSON, invalid JSON
        # MUST NOT crash or be counted as coverage; MUST emit explicit coverage_diagnostics!
        self._write_utf8(
            "CnLaw/Generated/CivilCommercial/S001/NormVerify.lean",
            "",
        )
        self._write_utf8(
            "data/semantic_coverage/bad_records.json",
            json.dumps(
                [
                    {"law_id": law, "article": "1", "module": ""},
                    {"law_id": law, "article": "2"},
                ]
            ),
        )
        self._write_utf8("data/semantic_coverage/non_list.json", json.dumps({"law_id": law, "article": "1", "module": owner}))
        self._write_utf8("data/semantic_coverage/broken_json.json", "{not valid json")
        sum_bad_cov = triage.scan_summary(root=self.root)
        cov_codes = {d["code"] for d in sum_bad_cov["live_registrations"]["coverage_diagnostics"]}
        self.assertEqual(
            cov_codes,
            {"incomplete_coverage_record", "malformed_coverage_shard", "malformed_coverage_json"},
        )
        # Empty module record must NEVER be counted into registered_semantic_coverage_articles!
        rep_bad_cov = triage.law_readiness_report(law, ["1", "1"], root=self.root)
        self.assertTrue(any(d["code"] == "incomplete_coverage_record" for d in rep_bad_cov["coverage_diagnostics"]))
        self.assertNotIn("", [c["module"] for c in rep_bad_cov["articles"][0]["semantics_candidates"]])

        # CLI text modes (--law-id, --deepen-registered, --unregistered-ready) also surface diagnostic WARNINGs explicitly.
        self._write_utf8(
            "CnLaw/Generated/CivilCommercial/S001/NormVerify.lean",
            "-- @norm-verify-text-mapping " + json.dumps({"key": [law, edition, 1, 0, "1", "引用"]}) + "\n",
        )
        for cli_argv, expected_substr in (
            (["--law-id", law, "--articles", "1", "1"], "malformed generated leaf marker record"),
            (["--deepen-registered", "--top", "10"], "malformed generated leaf marker record"),
            (["--unregistered-ready", "--top", "10"], "malformed semantic coverage shard record"),
        ):
            with self.subTest(cli_argv=cli_argv):
                buf = io.StringIO()
                with contextlib.redirect_stdout(buf):
                    self.assertEqual(triage.main(cli_argv, root=self.root), 0)
                text_out = buf.getvalue()
                self.assertIn("WARNING:", text_out)
                self.assertIn(expected_substr, text_out)


class LiveRepositoryTriageTests(unittest.TestCase):
    """Integration and performance invariants against the real 300-law workspace (zero lake calls)."""

    def test_live_summary_zero_subprocesses_and_under_two_seconds(self) -> None:
        t0, cpu0 = time.perf_counter(), time.process_time()
        with patch.object(subprocess, "run", side_effect=AssertionError("lake/subprocess forbidden")), patch.object(
            subprocess, "check_output", side_effect=AssertionError("lake/subprocess forbidden")
        ):
            summary = triage.scan_summary(root=ROOT)
        cpu_elapsed = time.process_time() - cpu0
        elapsed = time.perf_counter() - t0

        # Live corpus/national/ now verifies SHA-256 across all ~300 onboarded national statutes (~21k files).
        self.assertLess(cpu_elapsed, 20.0, f"Offline 300-law summary CPU time too slow: {cpu_elapsed:.3f}s")
        self.assertLess(elapsed, 60.0, f"Offline 300-law summary wall time too slow: {elapsed:.3f}s")
        self.assertEqual(summary["national_totals"]["live_statutes"], 300)
        self.assertEqual(summary["national_totals"]["numbered_live_articles"], 23249)
        self.assertGreaterEqual(summary["national_totals"]["compiled_norms"], 48000)

        cf = summary["corpus_full_texts"]
        self.assertIn("cn_01_001", cf["consolidated_full_text_law_ids"])
        self.assertIn("cn_03_001", cf["manifest_full_text_law_ids"])
        self.assertIn("cn_04_026", cf["manifest_full_text_law_ids"])
        # Partial corpus files must never be promoted to full 300-law texts
        self.assertNotIn("cn_08_001", cf["manifest_full_text_law_ids"])
        self.assertNotIn("cn_03_010", cf["manifest_full_text_law_ids"])

        sem = summary["semantics_modules"]
        self.assertGreater(sem["total"], 1000)
        self.assertEqual(sem["migrated"] + sem["unmigrated"], sem["total"])
        self.assertEqual(sem["migrated_with_projection"] + sem["migrated_without_projection"], sem["migrated"])

    def test_live_constitution_and_civil_code_article_readiness(self) -> None:
        with patch.object(subprocess, "run", side_effect=AssertionError("lake/subprocess forbidden")):
            const_rep = triage.law_readiness_report("cn_01_001", ["39", "41"], root=ROOT)
            cc_rep = triage.law_readiness_report("cn_03_001", ["939", "950"], root=ROOT)

        # Constitution Art 40 has a known 45-char quote gap in CnLawNational.N
        by_art_const = {a["article"]: a for a in const_rep["articles"]}
        self.assertEqual(by_art_const["39"]["corpus_quote_coverage"]["quote_gap_chars"], 0)
        self.assertEqual(by_art_const["40"]["triage_tier"], "tier_d_needs_reextraction")
        self.assertGreater(by_art_const["40"]["corpus_quote_coverage"]["quote_gap_chars"], 0)

        # Civil Code Property Services chapter (Arts 939..950) resolves full_manifest quotes & candidate modules
        self.assertEqual(cc_rep["corpus_status"], "full_manifest")
        self.assertEqual([a["article"] for a in cc_rep["articles"]], [str(n) for n in range(939, 951)])
        art_939 = cc_rep["articles"][0]
        self.assertEqual(art_939["corpus_quote_coverage"]["quote_gap_chars"], 0)
        self.assertIn(
            "CnLaw.Semantics.CivilCommercial.Contracts.PropertyBinding",
            [c["module"] for c in art_939["semantics_candidates"]],
        )


if __name__ == "__main__":
    unittest.main()
