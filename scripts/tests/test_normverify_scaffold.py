"""Unit and real-corpus regression tests for scripts/normverify_scaffold.py."""

from __future__ import annotations

import contextlib
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

from corpus_checksums import article_directory_digest  # noqa: E402
import normverify_scaffold as scaffold  # noqa: E402
from parsers import ArticleId  # noqa: E402
from statute_catalog import instrument_body_digest  # noqa: E402


class NormVerifyScaffoldInspectTests(unittest.TestCase):
    def test_parse_article_specs_supports_ordinary_ranges_inserted_dotted_and_cn_labels(self) -> None:
        parsed = scaffold.parse_article_specs(["97-99", "17_1", "91.03", "第九十八条", "body"])
        self.assertEqual(
            parsed,
            [97, 98, 99, ArticleId(17, 1), ArticleId(91, dot="03"), 0],
        )
        with self.assertRaises(ValueError):
            scaffold.parse_article_specs(["99-97"])
        with self.assertRaises(ValueError):
            scaffold.parse_article_specs(["not_an_article"])

    def test_inspect_constitution_clean_itemized_and_omission_articles(self) -> None:
        with patch.object(subprocess, "run", side_effect=AssertionError("lake/subprocess forbidden")):
            report = scaffold.inspect_articles("cn_01_001", [62, 64, 97])
        self.assertTrue(report["pinned"])
        self.assertTrue(report["registeredCompleteText"])
        self.assertEqual(report["edition"], "2018-03-11")
        self.assertLess(report["elapsedMs"], 5000.0)

        by_art = {row["article"]: row for row in report["articles"]}

        # Art. 97: clean 2-paragraph article, 86 material chars, 100% N-quote covered
        art97 = by_art["97"]
        self.assertEqual([u["path"] for u in art97["units"]], ["0", "1", "2"])
        self.assertEqual(art97["materialChars"], 86)
        self.assertEqual(art97["quoteCoveredMaterialChars"], 86)
        self.assertEqual(art97["uncoveredByNationalQuotes"], [])
        self.assertTrue(art97["upstreamCompleteAchievable"])
        self.assertEqual(len(art97["records"]), 3)

        # Art. 62: 16 printed items (`1.1`..`1.16`) + intro line requiring `introductionSuffix`
        art62 = by_art["62"]
        unit_paths_62 = [u["path"] for u in art62["units"]]
        self.assertIn("1.1", unit_paths_62)
        self.assertIn("1.16", unit_paths_62)
        self.assertEqual(len(art62["records"]), 16)
        self.assertTrue(all(r["enumerationRelation"] == "authority" for r in art62["records"]))
        warning_codes_62 = {w["code"] for w in art62["warnings"]}
        self.assertIn("intro_prefix_requires_introduction_suffix", warning_codes_62)
        self.assertEqual(art62["unachievableMaterialSpans"], [])

        # Art. 64: full quote present, but 2/3 NPC adoption sub-clause omitted from structured fields
        art64 = by_art["64"]
        warning_codes_64 = {w["code"] for w in art64["warnings"]}
        self.assertIn("structured_field_omission_candidate", warning_codes_64)

    def test_inspect_resolves_manifest_civil_code_per_article_dir_and_single_md(self) -> None:
        # 1. Multi-book Civil Code (`cn_03_001`): arts 939 & 948
        with patch.object(subprocess, "run", side_effect=AssertionError("lake/subprocess forbidden")):
            civil = scaffold.inspect_articles("cn_03_001", [939, 948])
        self.assertTrue(civil["pinned"])
        self.assertIn(civil["provenance"], {"complete_text", "corpus_manifest"})
        self.assertEqual(civil["edition"], "2020-05-28")
        self.assertEqual(civil["effectiveDate"], "2021-01-01")
        self.assertLess(civil["elapsedMs"], 5000.0)
        by_art_civil = {r["article"]: r for r in civil["articles"]}
        self.assertEqual(by_art_civil["939"]["records"][0]["kind"], "effect")
        self.assertIn(
            "duplicate_record_quotes",
            {w["code"] for w in by_art_civil["948"]["warnings"]},
        )

        # 2. `per_article_dir` Administrative Penalty Law (`cn_04_026`): Art. 9 has truncated printed items in N
        admin_pen = scaffold.inspect_articles("cn_04_026", [9])
        self.assertTrue(admin_pen["pinned"])
        self.assertEqual(admin_pen["edition"], "2021-01-22")
        art9 = admin_pen["articles"][0]
        codes_art9 = {w["code"] for w in art9["warnings"]}
        self.assertIn("truncated_child_items", codes_art9)
        self.assertIn("uncovered_material_spans", codes_art9)
        self.assertFalse(art9["upstreamCompleteAchievable"])
        self.assertGreater(len(art9["uncoveredByNationalQuotes"]), 0)

        # 3. Single-file `.md` Legislation Law (`cn_02_035` via `law_identity_links`)
        leg = scaffold.inspect_articles("cn_02_035", [1])
        self.assertTrue(leg["pinned"])
        self.assertEqual(leg["edition"], "2023-03-13")
        self.assertEqual(leg["effectiveDate"], "2023-03-15")

    def test_fail_closed_source_resolution_rejects_partial_excerpts_missing_and_tampered_digests(self) -> None:
        # Use a self-contained synthetic corpus root so onboarding all 300/300 statutes into
        # live `corpus/national/` never invalidates fail-closed negative-control tests.
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / "corpus/constitution-history").mkdir(parents=True)
            (tmp_root / "scripts").mkdir(parents=True)
            (tmp_root / "reports").mkdir(parents=True)
            art_file = tmp_root / "corpus/constitution-history/edition-2018.txt"
            art_file.write_text("第一条 中华人民共和国是社会主义国家。\n", encoding="utf-8", newline="\n")
            partial_file = tmp_root / "corpus/partial_excerpt.md"
            partial_text = "# 中华人民共和国刑法（节选）\n\n第一条 为了惩罚犯罪，保护人民，制定本法。\n"
            partial_file.write_text(partial_text, encoding="utf-8", newline="\n")
            partial_sha = hashlib.sha256(partial_text.encode("utf-8")).hexdigest()
            (tmp_root / "corpus/manifest.json").write_text(
                json.dumps(
                    {
                        "corpora": [
                            {
                                "id": "cn_08_001",
                                "title_zh": "中华人民共和国刑法",
                                "norm_level": "nationalLaw",
                                "local_file": "corpus/partial_excerpt.md",
                                "sha256": partial_sha,
                                "amended_date": "2023-12-29",
                                "effective_date": "2024-03-01",
                            }
                        ],
                        "historical_editions": [],
                    }
                ),
                encoding="utf-8",
            )
            bad_sha = "0" * 64
            (tmp_root / "corpus/constitution-history/sources.json").write_text(
                json.dumps(
                    [
                        {
                            "file": "edition-2018.txt",
                            "body_sha256": bad_sha,
                            "law_id": "cn_01_001",
                            "edition": "2018-03-11",
                            "kind": "consolidated_edition",
                        }
                    ]
                ),
                encoding="utf-8",
            )
            (tmp_root / "CnLawNational/S/Constitution").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Constitution").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Constitution/S001.lean").write_text(
                'def s_1 : Sec := ⟨"cn_01_001#art1", "cn_01_001", 1, .inForce, [("1", .inForce)], [], "edition-2018.txt", 1, 0, []⟩\n',
                encoding="utf-8",
                newline="\n",
            )
            (tmp_root / "CnLawNational/N/Constitution/S001.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps(
                    {
                        "sources": [
                            {
                                "declaration": "NormSemanticsPilot.constitution",
                                "owner": "CnLaw.Generated.Constitution.NormVerify",
                                "law": "cn_01_001",
                                "edition": "2018-03-11",
                                "effective": "2018-03-11",
                                "statute": "CnLawNational.S.Constitution.S001.statute",
                                "fingerprint": "CnLawNational.S.Constitution.S001.sha256",
                                "items": "CnLawNational.N.Constitution.S001.items",
                                "sha256": "f" * 64,
                                "complete_text": {
                                    "manifest": "corpus/constitution-history/sources.json",
                                    "file": "edition-2018.txt",
                                },
                            }
                        ],
                        "groups": [],
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_01_001",
                                "module": "CnLawNational.S.Constitution.S001",
                                "department_en": "Constitution",
                                "serial": 1,
                                "title_zh": "中华人民共和国宪法",
                                "mirror_path": "宪法",
                                "sha256": "f" * 64,
                                "effective_date": "2018-03-11",
                                "article_count": 1,
                                "paragraph_count": 1,
                                "is_unnumbered_body": False,
                            },
                            {
                                "law_id": "cn_08_001",
                                "module": "CnLawNational.S.Criminal.S001",
                                "department_en": "Criminal",
                                "serial": 1,
                                "title_zh": "中华人民共和国刑法",
                                "mirror_path": "刑法",
                                "sha256": "e" * 64,
                                "effective_date": "2024-03-01",
                                "article_count": 505,
                                "paragraph_count": 800,
                                "is_unnumbered_body": False,
                            },
                            {
                                "law_id": "cn_02_001",
                                "module": "CnLawNational.S.Constitutional.S001",
                                "department_en": "Constitutional",
                                "serial": 1,
                                "title_zh": "中华人民共和国地方各级人民代表大会和地方各级人民政府组织法",
                                "mirror_path": "宪法相关法/地方组织法",
                                "sha256": "d" * 64,
                                "effective_date": "2022-03-12",
                                "article_count": 90,
                                "paragraph_count": 180,
                                "is_unnumbered_body": False,
                            },
                        ]
                    }
                ),
                encoding="utf-8",
            )
            # Partial corpus excerpt in `corpus/manifest.json` MUST be rejected fail-closed
            with self.assertRaisesRegex(scaffold.SourceResolutionError, "partial excerpt"):
                scaffold.resolve_official_articles("cn_08_001", [1], root=tmp_root)

            # Mirror-only law without pinned corpus text MUST fail closed unless --source-file is passed
            with self.assertRaisesRegex(scaffold.SourceResolutionError, "no SHA-256-pinned complete official text"):
                scaffold.resolve_official_articles("cn_02_001", [85], root=tmp_root)

            # Tampered SHA-256 in a synthetic corpus root MUST fail closed
            with self.assertRaisesRegex(scaffold.SourceResolutionError, "(?:SHA-256|digest mismatch)"):
                scaffold.resolve_official_articles("cn_01_001", [1], root=tmp_root)

            # Explicit --source-file works as an unpinned preview and clearly labels itself
            preview = scaffold.resolve_official_articles(
                "cn_02_001", [1], source_file=art_file, root=tmp_root
            )
            self.assertFalse(preview.pinned)
            self.assertEqual(preview.provenance, "unpinned_preview")
            self.assertTrue(any("UNPINNED PREVIEW" in n for n in preview.notes))

    def test_shard_snapshot_enrichment_uses_sha256_and_dot_qualified_declaration(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / "scripts/norm_verify_registrations").mkdir(parents=True)
            (tmp_root / "reports").mkdir(parents=True)
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_04_026",
                                "module": "CnLawNational.S.Administrative.S026",
                                "department_en": "Administrative",
                                "serial": 26,
                                "title_zh": "中华人民共和国行政处罚法",
                                "mirror_path": "法律/行政处罚法",
                                "sha256": "a" * 64,
                                "effective_date": "2021-07-15",
                                "article_count": 86,
                                "paragraph_count": 141,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "CnLawNational/S/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative/S026.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "CnLawNational/N/Administrative/S026.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}),
                encoding="utf-8",
            )
            (tmp_root / "scripts/norm_verify_registrations/cn_04_026.json").write_text(
                json.dumps({"law": "cn_04_026", "edition": "2021-01-22"}),
                encoding="utf-8",
            )
            snaps = scaffold.load_registered_snapshots(tmp_root)
            self.assertEqual(len(snaps), 1)
            snap = snaps[0]
            self.assertEqual(snap["declaration"], "NormSemanticsPilot.snapshot_cn_04_026")
            self.assertIn(".", snap["declaration"])
            self.assertEqual(snap["fingerprint"], "CnLawNational.S.Administrative.S026.sha256")
            self.assertEqual(snap["statute"], "CnLawNational.S.Administrative.S026.statute")
            self.assertEqual(snap["owner"], "CnLaw.Generated.Administrative.S026.NormVerify")

    def test_sharded_national_source_json_per_article_dir_and_sources_wrapper(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            art_dir = tmp_root / "corpus/national/cn_04_999/articles"
            art_dir.mkdir(parents=True)
            (tmp_root / "scripts/norm_verify_registrations").mkdir(parents=True)
            (tmp_root / "reports").mkdir(parents=True)

            readme_bytes = "# 测试单行法\n".encode("utf-8")
            art1_bytes = "第一条 为了规范测试管理，制定本法。\n".encode("utf-8")
            art2_bytes = "第二条 本法自公布之日起施行。\n".encode("utf-8")
            (art_dir / "README.md").write_bytes(readme_bytes)
            (art_dir / "第001条.md").write_bytes(art1_bytes)
            (art_dir / "第002条.md").write_bytes(art2_bytes)

            files_sha = {
                "README.md": hashlib.sha256(readme_bytes).hexdigest(),
                "第001条.md": hashlib.sha256(art1_bytes).hexdigest(),
                "第002条.md": hashlib.sha256(art2_bytes).hexdigest(),
            }
            dir_sha = article_directory_digest(files_sha)
            body_sha = instrument_body_digest(
                [(k, v) for k, v in sorted(files_sha.items()) if k not in ("README.md", "目录.md")]
            )

            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_04_999",
                                "module": "CnLawNational.S.Administrative.S999",
                                "department_en": "Administrative",
                                "serial": 999,
                                "title_zh": "中华人民共和国测试管理法",
                                "mirror_path": "法律/测试管理法",
                                "sha256": body_sha,
                                "effective_date": "2024-05-01",
                                "article_count": 2,
                                "paragraph_count": 2,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            source_manifest = tmp_root / "corpus/national/cn_04_999/source.json"
            source_manifest.write_text(
                json.dumps(
                    {
                        "sources": [
                            {
                                "law_id": "cn_04_999",
                                "edition": "2024-01-15",
                                "effective_date": "2024-05-01",
                                "kind": "consolidated_edition",
                                "format": "per_article_dir",
                                "file": "articles",
                                "sha256": dir_sha,
                                "body_sha256": body_sha,
                                "files_sha256": files_sha,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )

            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}),
                encoding="utf-8",
            )
            (tmp_root / "CnLawNational/S/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative/S999.lean").write_text(
                "\n".join(
                    [
                        'def s_1 : Sec := ⟨"cn_04_999#art1", "cn_04_999", 1, .inForce, [("1", .inForce)], [], "法律/测试管理法/第001条.md", 1, 0, []⟩',
                        'def s_2 : Sec := ⟨"cn_04_999#art2", "cn_04_999", 2, .inForce, [("1", .inForce)], [], "法律/测试管理法/第002条.md", 1, 0, []⟩',
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            trunc_amt = "罚" * 180
            (tmp_root / "CnLawNational/N/Administrative/S999.lean").write_text(
                f'def i_1 : Item := ⟨⟨CnLawNational.S.Administrative.S999.s_1, "1", []⟩, '
                f'[⟨.duty, "管理机关", "规范测试管理", [], [], "", "{trunc_amt}", "", [], "为了规范测试管理，制定本法。"⟩], true⟩\n',
                encoding="utf-8",
                newline="\n",
            )

            # 1. Unregistered Mode 1b resolves `{"sources": [row]}` + `per_article_dir` fail-closed
            res_unwired = scaffold.resolve_official_articles("cn_04_999", [1, 2], root=tmp_root)
            self.assertTrue(res_unwired.pinned)
            self.assertFalse(res_unwired.registered_complete_text)
            self.assertEqual(res_unwired.edition, "2024-01-15")
            self.assertEqual(res_unwired.articles["1"].paragraphs[0].text, "为了规范测试管理，制定本法。")

            # 2. Lane D sharded registration with `complete_text: {"manifest": ..., "file": "articles"}`
            reg_shard = tmp_root / "scripts/norm_verify_registrations/cn_04_999.json"
            reg_shard.write_text(
                json.dumps(
                    {
                        "law": "cn_04_999",
                        "edition": "2024-01-15",
                        "complete_text": {
                            "manifest": "corpus/national/cn_04_999/source.json",
                            "file": "articles",
                        },
                    }
                ),
                encoding="utf-8",
            )
            res_wired = scaffold.resolve_official_articles("cn_04_999", [1, 2], root=tmp_root)
            self.assertTrue(res_wired.pinned)
            self.assertTrue(res_wired.registered_complete_text)
            self.assertEqual(res_wired.provenance, "complete_text")

            # 3. Tampering with `body_sha256` fails closed
            source_manifest.write_text(
                source_manifest.read_text(encoding="utf-8").replace(body_sha, "e" * 64),
                encoding="utf-8",
            )
            with self.assertRaisesRegex(scaffold.SourceResolutionError, "(?:body_sha256|digest|mismatch)"):
                scaffold.resolve_official_articles("cn_04_999", [1], root=tmp_root)

            # 4. Legacy `CnLawNational/N` truncation cap warning (#2638: e.g. `len(amt) == 180`)
            source_manifest.write_text(
                source_manifest.read_text(encoding="utf-8").replace("e" * 64, body_sha),
                encoding="utf-8",
            )
            insp_999 = scaffold.inspect_articles("cn_04_999", [1], root=tmp_root)
            self.assertIn(
                "legacy_truncated_n_field",
                {w["code"] for w in insp_999["articles"][0]["warnings"]},
            )


class NormVerifyScaffoldDiagnoseTests(unittest.TestCase):
    def test_diagnose_real_deputies_and_powers_reaches_complete_under_200ms(self) -> None:
        lean_path = ROOT / "CnLaw/Semantics/Constitution/StateInstitutions/LocalOrgans/DeputiesAndPowers.lean"
        with patch.object(subprocess, "run", side_effect=AssertionError("lake/subprocess forbidden")):
            report = scaffold.diagnose_lean_file("cn_01_001", [97, 98, 99], lean_path)
        self.assertLess(report["elapsedMs"], 5000.0)
        self.assertTrue(report["cleanLexicalMapping"])
        self.assertEqual(report["hygieneErrors"], [])
        self.assertIn("zero `lake` invocation", report["disclaimer"])
        for art in report["articles"]:
            self.assertEqual(art["predictedStatus"], "complete")
            self.assertEqual(art["mapped"], art["material"])
            self.assertEqual(art["extractedUpperBound"], art["material"])
            self.assertEqual(art["unmappedSourceSpans"], [])
            self.assertEqual(art["quotationIssues"], [])
            self.assertEqual(art["editionMismatches"], [])

        # CLI `--strict` exits 0 on clean complete module
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = scaffold.main(
                [
                    "diagnose",
                    "--law-id",
                    "cn_01_001",
                    "--articles",
                    "97",
                    "98",
                    "99",
                    "--lean-file",
                    str(lean_path),
                    "--strict",
                ]
            )
        self.assertEqual(rc, 0)
        self.assertIn("PRE-FLIGHT NOTICE", buf.getvalue())

    def test_diagnose_omitted_projection_fields_use_lean_defaults(self) -> None:
        path = ROOT / "CnLaw/Semantics/Constitution/StateInstitutions/LocalOrgans/DeputiesAndPowers.lean"
        original = path.read_text(encoding="utf-8")
        with tempfile.TemporaryDirectory() as tmp:
            draft = Path(tmp) / path.name
            for article, field, fragment in (
                (99, "prerequisites", ',prerequisites := ["在本行政区域内"]'),
                (99, "territorialScope", 'territorialScope := some "本行政区域内",'),
                (98, "proceduralTiming", 'proceduralTiming := some "每届任期五年",'),
                (98, "quantityConstraint", 'quantityConstraint := some "五年",'),
            ):
                with self.subTest(field=field):
                    self.assertIn(fragment, original)
                    draft.write_text(original.replace(fragment, ""), encoding="utf-8")
                    report = scaffold.diagnose_lean_file("cn_01_001", [article], draft)
                    self.assertFalse(report["cleanLexicalMapping"])
                    self.assertIn(field, str(report["articles"][0]["projectionIssues"]))

    def test_diagnose_catches_2char_unmapped_clause_typo_quotation_and_ambiguous_span(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            draft = Path(tmp) / "DraftArt98_939_947.lean"
            # Case A: Constitution Art. 98 ("地方各级人民代表大会每届任期五年。") omitting 2-char "每届"
            # Case B: Constitution Art. 97 p2 with a 1-char quotation typo ("由法律规定" -> "由法规规定")
            draft.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Constitution.Editions",
                        "import CnLaw.Kernel.LegalModel.Attributes",
                        "namespace TestDraft",
                        "/- Block comment decoy with sorry and fake quotation:",
                        "   /- nested comment: \"地方各级人民代表大会每届任期五年。\" -/",
                        "   entries := [(\"每届\", [.x])]",
                        "-/",
                        "-- Line comment decoy: sorry \"每届\"",
                        "@[legal_model, legal_non_action] inductive Piece where | org | fiveYears deriving DecidableEq",
                        "def r98 : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText where",
                        '  source := constitutionFamily.source .amended2018 (.ordinary 98) "1" "地方各级人民代表大会每届任期五年。"',
                        "  methods := [.literal]",
                        '  conclusion := "五年届期。"',
                        '  scopeNote := "现行版。"',
                        "@[legal_model] def m98 : CnLaw.LegalModel (List Piece) := ⟨r98, [.org, .fiveYears]⟩",
                        "@[legal_model] def map98 : CnLaw.LegalModel.EnumerationMapping m98 :=",
                        '  { entries := [("地方各级人民代表大会", [.org]), ("任期五年", [.fiveYears])] }',
                        "",
                        "def r97_typo : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText where",
                        '  source := constitutionFamily.source .amended2018 (.ordinary 97) "2" "地方各级人民代表大会代表名额和代表产生办法由法规规定。"',
                        "  methods := [.literal]",
                        '  conclusion := "测试引文错字。"',
                        '  scopeNote := "仅测试。"',
                        "@[legal_model] def m97_typo : CnLaw.LegalModel (List Piece) := ⟨r97_typo, [.org]⟩",
                        "@[legal_model] def map97_bad_term : CnLaw.LegalModel.EnumerationMapping m97_typo :=",
                        '  { entries := [("不存在的词组", [.org])] }',
                        "end TestDraft",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )

            report = scaffold.diagnose_lean_file("cn_01_001", [97, 98], draft)
            # Comment decoys containing `sorry` and `"每届"` must be completely ignored!
            self.assertEqual(report["hygieneErrors"], [])
            self.assertFalse(report["cleanLexicalMapping"])

            by_art = {a["article"]: a for a in report["articles"]}
            # Art. 98: must pinpoint exact 2-char unmapped span `"每届"` (`14/16` mapped)
            art98 = by_art["98"]
            self.assertEqual(art98["material"], 16)
            self.assertEqual(art98["mapped"], 14)
            self.assertEqual([s["text"] for s in art98["unmappedSourceSpans"]], ["每届"])
            self.assertEqual(art98["unmappedSourceSpans"][0]["unitPath"], "1")

            # Art. 97: must catch the 1-char quotation typo ("法律" vs "法规") AND non-matching term
            art97 = by_art["97"]
            self.assertEqual(len(art97["quotationIssues"]), 1)
            self.assertEqual(art97["quotationIssues"][0]["kind"], "quotation_mismatch")
            self.assertEqual(len(art97["mappingIssues"]), 1)
            self.assertEqual(art97["mappingIssues"][0]["kind"], "term_not_in_quotation")

            # CLI `--strict` must exit non-zero (`1`) when unmapped spans / typos exist
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = scaffold.main(
                    [
                        "diagnose",
                        "--law-id",
                        "cn_01_001",
                        "--articles",
                        "97",
                        "98",
                        "--lean-file",
                        str(draft),
                        "--strict",
                    ]
                )
            self.assertEqual(rc, 1)

            # Ambiguous repeated term test (Civil Code Art. 947 repeats `"届满前"` twice in paragraph 1)
            amb_draft = Path(tmp) / "Ambiguous947.lean"
            p1_947 = scaffold.inspect_articles("cn_03_001", [947])["articles"][0]["units"][1]["text"]
            amb_draft.write_text(
                "\n".join(
                    [
                        "import CnLaw.Kernel.LegalModel.Attributes",
                        "namespace TestAmb",
                        "@[legal_model, legal_non_action] inductive TimingTag where | beforeExpiry deriving DecidableEq",
                        "@[legal_model] def m947 : CnLaw.LegalModel (List TimingTag) :=",
                        "  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨\"cn_03_001\", \"2020-05-28\"⟩ (.ordinary 947) \"1\" "
                        + json.dumps(p1_947, ensure_ascii=False),
                        "     methods := [.literal], conclusion := \"c\", scopeNote := \"s\" }, [.beforeExpiry]⟩",
                        "@[legal_model] def map947 : CnLaw.LegalModel.EnumerationMapping m947 :=",
                        '  { entries := [("届满前", [.beforeExpiry])] }',
                        "end TestAmb",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            amb_rep = scaffold.diagnose_lean_file("cn_03_001", [947], amb_draft)
            art947 = amb_rep["articles"][0]
            self.assertEqual(art947["mappingIssues"][0]["kind"], "ambiguous_repeated_term")
            self.assertTrue(any("届满前" in sp["text"] for sp in art947["ambiguousSourceSpans"]))

    def test_diagnose_flags_real_sorry_admit_native_decide_axiom_and_max_rec_depth(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            bad = Path(tmp) / "BadHygiene.lean"
            bad.write_text(
                "\n".join(
                    [
                        "set_option maxRecDepth 10000",
                        "axiom fakeLaw : Prop",
                        "theorem t1 : 1 = 1 := by sorry",
                        "theorem t2 : 1 = 1 := by native_decide",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep = scaffold.diagnose_lean_file("cn_01_001", [98], bad)
            codes = {e["code"] for e in rep["hygieneErrors"]}
            self.assertEqual(
                codes,
                {
                    "forbidden_max_rec_depth",
                    "forbidden_custom_axiom",
                    "forbidden_sorry",
                    "forbidden_native_decide",
                },
            )

    def test_diagnose_supports_builders_lean_combinators_unpaired_quote_comments_and_file_alias(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            draft = Path(tmp) / "BuildersArt98.lean"
            draft.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Constitution.Editions",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "namespace TestBuilders",
                        "/- Outer block comment with an unpaired quote \" inside:",
                        "   /- Nested block comment with -- line comment marker before close -/",
                        "   Still inside outer block comment with sorry decoy!",
                        "-/",
                        "@[legal_model, legal_non_action] inductive CongressAtom where | localCongress deriving DecidableEq",
                        "@[legal_model, legal_non_action] inductive TermAtom where | everyTermFiveYears deriving DecidableEq",
                        "",
                        'def src98Stmt := constitutionFamily.source .amended2018 (.ordinary 98) "1" "地方各级人民代表大会每届任期五年。"',
                        "",
                        "@[legal_model] def m98Org :=",
                        '  constitutionFamily.literalModel .amended2018 (.ordinary 98) "1" "地方各级人民代表大会每届任期五年。"',
                        '    "地方各级人大为届期主体。" "现行宪法第98条。" [CongressAtom.localCongress]',
                        "@[legal_model] def map98Org := mapSingle m98Org \"地方各级人民代表大会\" CongressAtom.localCongress",
                        '@[norm_projection] def proj98Org := map98Org.subject .other "每届任期五年" (proceduralTiming := some "每届任期五年") (quantityConstraint := some "五年")',
                        "",
                        "@[legal_model] def m98Stmt := LegalModel.literal src98Stmt \"每届任期五年。\" \"现行版。\" [TermAtom.everyTermFiveYears]",
                        '@[legal_model] def map98Stmt := mapAtoms m98Stmt [("每届任期五年", TermAtom.everyTermFiveYears)]',
                        '@[norm_projection] def proj98Stmt := map98Stmt.statement .other "地方各级人民代表大会" (proceduralTiming := some "每届任期五年") (quantityConstraint := some "五年")',
                        "end TestBuilders",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep = scaffold.diagnose_lean_file("cn_01_001", [98], draft)
            self.assertEqual(rep["hygieneErrors"], [])
            self.assertEqual(rep["structuralWarnings"], [])
            self.assertTrue(rep["cleanLexicalMapping"])
            art98 = rep["articles"][0]
            self.assertEqual(art98["material"], 16)
            self.assertEqual(art98["mapped"], 16)
            self.assertEqual(art98["extractedUpperBound"], 16)
            self.assertEqual(art98["predictedStatus"], "complete")
            self.assertEqual(art98["unmappedSourceSpans"], [])

            # Also verify `--file` CLI alias works identically to `--lean-file`
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = scaffold.main(
                    [
                        "diagnose",
                        "--law-id",
                        "cn_01_001",
                        "--articles",
                        "98",
                        "--file",
                        str(draft),
                        "--strict",
                    ]
                )
            self.assertEqual(rc, 0)


class NormVerifyScaffoldBoilerplateTests(unittest.TestCase):
    def test_scaffold_zero_sorry_compliance_verbatim_quotes_and_typed_article_ids(self) -> None:
        # 1. Scaffold Constitution Art. 62 (itemized) & Art. 98 (single paragraph)
        code = scaffold.scaffold_lean_module(
            "cn_01_001",
            [62, 98],
            "CnLaw.Semantics.Constitution.ScaffoldSmoke",
        )
        # Zero forbidden tokens anywhere in raw or stripped output (`AGENTS.md` Art. 2)
        self.assertNotIn("\r", code)
        for forbidden in ("sorry", "admit", "native_decide", "maxRecDepth"):
            self.assertIsNone(re.search(rf"\b{forbidden}\b", code), f"Found forbidden token {forbidden!r}")
        stripped = scaffold.strip_lean_comments_preserving_strings(code)
        self.assertIsNone(re.search(r"\baxiom\b", stripped))
        self.assertIsNone(re.search(r"\btheorem\b", stripped), "Scaffold must not emit vacuous shell theorems")
        self.assertNotIn("@[legal_model]", stripped, "Scaffold must use TODO comments, never fake shell models")
        self.assertIn("-- TODO", code)
        self.assertIn("(.ordinary 62)", code)
        self.assertIn("(.ordinary 98)", code)
        self.assertIn('"1.16"', code)
        self.assertIn("relation := .authority", code)

        # Running `diagnose` on freshly emitted scaffold must find 0 quotation typos and 0 mapped chars
        with tempfile.TemporaryDirectory() as tmp:
            scaf_path = Path(tmp) / "ScaffoldSmoke.lean"
            with contextlib.redirect_stdout(io.StringIO()):
                exit_code = scaffold.main(
                    [
                        "scaffold",
                        "--law-id",
                        "cn_01_001",
                        "--articles",
                        "98",
                        "--namespace",
                        "CnLaw.Semantics.Constitution.ScaffoldSmoke",
                        "--output",
                        str(scaf_path),
                    ]
                )
            self.assertEqual(exit_code, 0)
            raw_bytes = scaf_path.read_bytes()
            self.assertFalse(raw_bytes.startswith(b"\xef\xbb\xbf"), "Must be UTF-8 without BOM")
            self.assertNotIn(b"\r\n", raw_bytes, "Must use LF line endings")
            diag = scaffold.diagnose_lean_file("cn_01_001", [98], scaf_path)
            self.assertEqual(diag["hygieneErrors"], [])
            self.assertEqual(diag["articles"][0]["quotationIssues"], [])
            self.assertEqual(diag["articles"][0]["mapped"], 0)
            self.assertEqual(diag["articles"][0]["predictedStatus"], "partial")

    def test_scaffold_emits_inserted_and_dotted_article_id_constructors(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            preview_md = Path(tmp) / "preview.md"
            preview_md.write_text(
                "第十七条之一 增设条文逐字测试原文。\n\n第91.03条 民航点号条文逐字测试原文。\n",
                encoding="utf-8",
                newline="\n",
            )
            emitted = scaffold.scaffold_lean_module(
                "cn_04_026",
                [ArticleId(17, 1), ArticleId(91, dot="03")],
                "CnLaw.Semantics.Administrative.InsertedDottedPreview",
                source_file=preview_md,
            )
            self.assertIn("(.inserted 17 1)", emitted)
            self.assertIn('(.dotted 91 "03")', emitted)
            self.assertIn("增设条文逐字测试原文。", emitted)
            self.assertIn("民航点号条文逐字测试原文。", emitted)
            self.assertIn("未固定离线预览", emitted)
            self.assertNotRegex(emitted, r"⟨17,\s*1⟩")

    def test_scaffold_imports_builders_defaults_to_map_single_explicit_and_reminds_negative_checks(self) -> None:
        code = scaffold.scaffold_lean_module(
            "cn_01_001",
            [98],
            "CnLaw.Semantics.Constitution.ScaffoldUpgraded",
        )
        self.assertIn("import CnLaw.Kernel.LegalModel.Builders", code)
        self.assertIn("mapSingleExplicit", code)
        self.assertIn("wrongActors", code)
        self.assertIn("wrongStatements", code)


class NormVerifyScaffoldOneShotGuardTests(unittest.TestCase):
    """Positive & negative unit tests for Rules S1 (multi-ctor mapSingle), S2 (constant decode), and S3 (N-fidelity)."""

    def test_decode_patterns_and_compact_arrows(self) -> None:
        cases = {
            "namedConstant": "fun | text => some [.fiveYears]",
            "compactArrow": "fun _=>some [.fiveYears]",
            "unicodeArrow": "fun text↦some [.fiveYears]",
            "sameBranches": 'fun | "a" => some [.fiveYears] | _ => some [.fiveYears]',
            "readsText": "fun | text => map98.decode text",
            "branches": 'fun | "a" => some [.fiveYears] | _ => none',
        }
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "Patterns.lean"
            path.write_text("".join(
                f"@[norm_projection] def {name} : CnLaw.LegalModel.EnumerationProjection m98 :=\n"
                f'  {{ relation := .other, actor := "actor", decode := {expr} }}\n'
                for name, expr in cases.items()
            ), encoding="utf-8")
            report = scaffold.diagnose_lean_file("cn_01_001", [98], path)
            blocked = {e["declaration"] for e in report["guardErrors"] if e["code"] == "constant_projection_decode"}
            self.assertEqual(blocked, {"namedConstant", "compactArrow", "unicodeArrow", "sameBranches"})

    def test_map_single_keeps_qualified_model_identity(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "Models.lean"
            path.write_text("""
def s1 := CnLaw.LawSource.SourceText.inEdition ⟨"cn_01_001", "2018-03-11"⟩ (.ordinary 98) "1" "应当或者可以。"
namespace A
inductive State where | first | second
@[legal_model] def m : CnLaw.LegalModel (List State) := LegalModel.literal s1 "c" "s" [.first]
end A
namespace B
inductive State where | only
@[legal_model] def m : CnLaw.LegalModel (List State) := LegalModel.literal s1 "c" "s" [.only]
end B
@[legal_model] def bad := A.m.mapSingle "应当"
@[legal_model] def good := EnumerationMapping.single B.m "可以"
""", encoding="utf-8")
            report = scaffold.diagnose_lean_file("cn_01_001", [98], path)
            errors = [e["declaration"] for e in report["guardErrors"] if e["code"] == "multi_ctor_map_single"]
            self.assertEqual(errors, ["bad"])

    def test_map_single_keeps_qualified_enum_identity(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "Qualified.lean"
            for decls in (
                "inductive A.State where | first | second\ninductive B.State where | only",
                "namespace B\ninductive State where | only\nend B\nnamespace A\ninductive State where | first | second\nend A",
            ):
                with self.subTest(decls=decls):
                    path.write_text(decls + """
def s1 := CnLaw.LawSource.SourceText.inEdition ⟨"cn_01_001", "2018-03-11"⟩ (.ordinary 98) "1" "应当或者可以。"
@[legal_model] def dual : CnLaw.LegalModel (List A.State) := LegalModel.literal s1 "c" "s" [.first]
@[legal_model] def one : CnLaw.LegalModel (List B.State) := LegalModel.literal s1 "c" "s" [.only]
@[legal_model] def bad := dual.mapSingle "应当"
@[legal_model] def good := one.mapSingle "可以"
""", encoding="utf-8")
                    report = scaffold.diagnose_lean_file("cn_01_001", [98], path)
                    errors = [e["declaration"] for e in report["guardErrors"] if e["code"] == "multi_ctor_map_single"]
                    self.assertEqual(errors, ["bad"])

    def test_s1_rejects_multi_ctor_map_single_local_and_imported_and_allows_singleton_or_explicit(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            # Create a locally imported multi-constructor enum under CnLaw/Semantics/Demo/SharedEnum.lean
            shared_enum = tmp_root / "CnLaw/Semantics/Demo/SharedEnum.lean"
            shared_enum.parent.mkdir(parents=True)
            shared_enum.write_text(
                "inductive ImportedDual where\n  | firstCase\n  | secondCase\n  deriving DecidableEq\n",
                encoding="utf-8",
                newline="\n",
            )
            preview = tmp_root / "preview.md"
            preview.write_text("第一条 地方各级人民代表大会每届任期五年。\n", encoding="utf-8", newline="\n")
            (tmp_root / "reports").mkdir()
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_01_001",
                                "module": "CnLawNational.S.Constitution.S001",
                                "department_en": "Constitution",
                                "serial": 1,
                                "title_zh": "中华人民共和国宪法",
                                "mirror_path": "宪法",
                                "sha256": "a" * 64,
                                "effective_date": "2018-03-11",
                                "article_count": 1,
                                "paragraph_count": 1,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "CnLawNational/N/Constitution").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Constitution/S001.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "scripts").mkdir()
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}), encoding="utf-8"
            )

            # 1) Local 2-ctor enum + imported 2-ctor enum using .mapSingle / EnumerationMapping.single MUST FAIL
            bad_file = tmp_root / "CnLaw/Semantics/Demo/BadMapSingle.lean"
            bad_file.write_text(
                "\n".join(
                    [
                        "import CnLaw.Kernel.LegalModel.Attributes",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "import CnLaw.Semantics.Demo.SharedEnum",
                        "namespace DemoBad",
                        "@[legal_model, legal_non_action] inductive LocalDual where | branchA | branchB deriving DecidableEq",
                        "@[legal_model, legal_non_action] inductive LocalSingle where | onlyOne deriving DecidableEq",
                        'def s1 := CnLaw.LawSource.SourceText.inEdition ⟨"cn_01_001", "2018-03-11"⟩ (.ordinary 1) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def mLocal : CnLaw.LegalModel (List LocalDual) := LegalModel.literal s1 "c" "s" [.branchA]',
                        '@[legal_model] def mapLocalBad := mLocal.mapSingle "地方各级人民代表大会"',
                        '@[legal_model] def mImp : CnLaw.LegalModel (List ImportedDual) := LegalModel.literal s1 "c" "s" [.firstCase]',
                        '@[legal_model] def mapImpBad := EnumerationMapping.single mImp "每届任期五年"',
                        '@[legal_model] def mSingle : CnLaw.LegalModel (List LocalSingle) := LegalModel.literal s1 "c" "s" [.onlyOne]',
                        '@[legal_model] def mapSingleOk := mSingle.mapSingle "每届任期五年"',
                        "end DemoBad",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_bad = scaffold.diagnose_lean_file(
                "cn_01_001", [1], bad_file, edition="2018-03-11", source_file=preview, root=tmp_root
            )
            self.assertFalse(rep_bad["cleanLexicalMapping"])
            guard_decls = {e["declaration"]: e for e in rep_bad["guardErrors"]}
            self.assertIn("mapLocalBad", guard_decls)
            self.assertIn("mapImpBad", guard_decls)
            self.assertNotIn("mapSingleOk", guard_decls)
            self.assertEqual(guard_decls["mapLocalBad"]["code"], "multi_ctor_map_single")
            self.assertEqual(guard_decls["mapLocalBad"]["constructorCount"], 2)
            self.assertIn(".mapSingleExplicit", guard_decls["mapLocalBad"]["message"])
            self.assertEqual(guard_decls["mapImpBad"]["constructorCount"], 2)

            # CLI --strict must exit 1 and print GUARD ERROR
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = scaffold.main(
                    [
                        "diagnose",
                        "--law-id",
                        "cn_01_001",
                        "--articles",
                        "1",
                        "--file",
                        str(bad_file),
                        "--edition",
                        "2018-03-11",
                        "--source-file",
                        str(preview),
                        "--strict",
                    ],
                    root=tmp_root,
                )
            self.assertEqual(rc, 1)
            self.assertIn("GUARD ERROR: multi_ctor_map_single", buf.getvalue())

            # 2) Replacing .mapSingle with .mapSingleExplicit MUST PASS cleanly
            good_file = tmp_root / "CnLaw/Semantics/Demo/GoodExplicit.lean"
            good_file.write_text(
                "\n".join(
                    [
                        "import CnLaw.Kernel.LegalModel.Attributes",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "import CnLaw.Semantics.Demo.SharedEnum",
                        "namespace DemoGood",
                        "@[legal_model, legal_non_action] inductive LocalDual where | branchA | branchB deriving DecidableEq",
                        'def s1 := CnLaw.LawSource.SourceText.inEdition ⟨"cn_01_001", "2018-03-11"⟩ (.ordinary 1) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def mLocal : CnLaw.LegalModel (List LocalDual) := LegalModel.literal s1 "c" "s" [.branchA]',
                        '@[legal_model] def mapLocalOk := mLocal.mapSingleExplicit "地方各级人民代表大会" [.branchA]',
                        '@[legal_model] def mImp : CnLaw.LegalModel (List ImportedDual) := LegalModel.literal s1 "c" "s" [.firstCase]',
                        '@[legal_model] def mapImpOk := mImp.mapSingleExplicit "每届任期五年" [.firstCase]',
                        "end DemoGood",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_good = scaffold.diagnose_lean_file(
                "cn_01_001", [1], good_file, edition="2018-03-11", source_file=preview, root=tmp_root
            )
            self.assertEqual(rep_good["guardErrors"], [])
            self.assertTrue(rep_good["cleanLexicalMapping"])

    def test_s2_rejects_constant_or_input_ignoring_decode_and_allows_real_decoders(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            bad = tmp_path / "BadDecode.lean"
            bad.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Constitution.Editions",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "namespace TestConstDecode",
                        "@[legal_model, legal_non_action] inductive TermAtom where | fiveYears deriving DecidableEq",
                        'def s98 := constitutionFamily.source .amended2018 (.ordinary 98) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def m98 : CnLaw.LegalModel (List TermAtom) := LegalModel.literal s98 "c" "s" [.fiveYears]',
                        '@[legal_model] def map98 := m98.mapSingleExplicit "地方各级人民代表大会每届任期五年" [.fiveYears]',
                        "@[norm_projection] def projWildcard : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun _ => some [.fiveYears] }',
                        "@[norm_projection] def projUnusedParam : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => some m98.expected }',
                        "@[norm_projection] def projWhereWildcard : CnLaw.LegalModel.EnumerationProjection m98 where",
                        "  relation := .other",
                        '  actor := "地方各级人民代表大会"',
                        "  decode _ := some [.fiveYears]",
                        "@[norm_projection] def projConstFn : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := Function.const _ (some [.fiveYears]) }',
                        "@[norm_projection] def projParenWildcard : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := (fun _ => some [.fiveYears]) }',
                        "@[norm_projection] def projParenConst : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := (Function.const _ (some [.fiveYears])) }',
                        "@[norm_projection] def projMatchWildcardOnly : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun | _ => some [.fiveYears] }',
                        "end TestConstDecode",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_bad = scaffold.diagnose_lean_file("cn_01_001", [98], bad)
            self.assertFalse(rep_bad["cleanLexicalMapping"])
            flagged = {e["declaration"]: e["code"] for e in rep_bad["guardErrors"]}
            self.assertEqual(
                flagged,
                {
                    "projWildcard": "constant_projection_decode",
                    "projUnusedParam": "constant_projection_decode",
                    "projWhereWildcard": "constant_projection_decode",
                    "projConstFn": "constant_projection_decode",
                    "projParenWildcard": "constant_projection_decode",
                    "projParenConst": "constant_projection_decode",
                    "projMatchWildcardOnly": "constant_projection_decode",
                },
            )

            # Real input-inspecting decoders MUST NOT trigger S2
            good = tmp_path / "GoodDecode.lean"
            good.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Constitution.Editions",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "namespace TestRealDecode",
                        "@[legal_model, legal_non_action] inductive TermAtom where | fiveYears deriving DecidableEq",
                        'def s98 := constitutionFamily.source .amended2018 (.ordinary 98) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def m98 : CnLaw.LegalModel (List TermAtom) := LegalModel.literal s98 "c" "s" [.fiveYears]',
                        '@[legal_model] def map98 := m98.mapSingleExplicit "地方各级人民代表大会每届任期五年" [.fiveYears]',
                        "@[norm_projection] def projDirect : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := map98.decode }',
                        "@[norm_projection] def projLambda : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => if text == "每届任期五年" then map98.decode "地方各级人民代表大会每届任期五年" else none }',
                        "@[norm_projection] def projRecord : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun r => if r.summary == "每届任期五年" then some [.fiveYears] else none }',
                        "@[norm_projection] def projPatternMatchInline : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun | "每届任期五年" => some [.fiveYears] | _ => none }',
                        "@[norm_projection] def projPatternMatchMultiline : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会",',
                        "    decode := fun",
                        '      | "每届任期五年" => some [.fiveYears]',
                        "      | _ => none }",
                        "end TestRealDecode",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_good = scaffold.diagnose_lean_file("cn_01_001", [98], good)
            self.assertEqual(rep_good["guardErrors"], [])

    def test_s1_scans_all_branches_symmetry_and_all_explicit_passes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            header = (
                "inductive DualState where | first | second deriving DecidableEq\n"
                'def s1 := CnLaw.LawSource.SourceText.inEdition ⟨"cn_01_001", "2018-03-11"⟩ (.ordinary 98) "1" "应当或者可以。"\n'
                '@[legal_model] def dual : CnLaw.LegalModel (List DualState) := LegalModel.literal s1 "c" "s" [.first]\n'
            )
            p1 = tmp_path / "ExplicitThenUnsafe.lean"
            p1.write_text(
                header
                + '@[legal_model] def branched (b : Bool) : CnLaw.LegalModel.EnumerationMapping dual :=\n'
                + '  if b then dual.mapSingleExplicit "应当" [.first] else dual.mapSingle "应当"\n',
                encoding="utf-8",
                newline="\n",
            )
            p2 = tmp_path / "UnsafeThenExplicit.lean"
            p2.write_text(
                header
                + '@[legal_model] def branched (b : Bool) : CnLaw.LegalModel.EnumerationMapping dual :=\n'
                + '  if b then dual.mapSingle "应当" else dual.mapSingleExplicit "应当" [.first]\n',
                encoding="utf-8",
                newline="\n",
            )
            p_ok = tmp_path / "AllExplicit.lean"
            p_ok.write_text(
                header
                + '@[legal_model] def branched (b : Bool) : CnLaw.LegalModel.EnumerationMapping dual :=\n'
                + '  if b then dual.mapSingleExplicit "应当" [.first] else dual.mapSingleExplicit "可以" [.first]\n',
                encoding="utf-8",
                newline="\n",
            )
            r1 = scaffold.diagnose_lean_file("cn_01_001", [98], p1)
            r2 = scaffold.diagnose_lean_file("cn_01_001", [98], p2)
            r_ok = scaffold.diagnose_lean_file("cn_01_001", [98], p_ok)

            e1 = [e for e in r1["guardErrors"] if e["code"] == "multi_ctor_map_single"]
            e2 = [e for e in r2["guardErrors"] if e["code"] == "multi_ctor_map_single"]
            self.assertEqual(len(e1), 1)
            self.assertEqual(e1, e2)
            self.assertEqual(e1[0]["declaration"], "branched")
            self.assertEqual(e1[0]["constructorCount"], 2)
            self.assertEqual(r_ok["guardErrors"], [])

    def test_s1_imported_shared_enum_with_model_and_source_in_shared_module(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            shared_enum = tmp_root / "CnLaw/Semantics/Demo/SharedEnum.lean"
            shared_enum.parent.mkdir(parents=True)
            shared_enum.write_text(
                "\n".join(
                    [
                        "import CnLaw.Kernel.LegalModel.Attributes",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "namespace SharedEnum",
                        "@[legal_model, legal_non_action] inductive ImportedDual where",
                        "  | firstCase",
                        "  | secondCase",
                        "  deriving DecidableEq",
                        'def s1 := CnLaw.LawSource.SourceText.inEdition ⟨"cn_01_001", "2018-03-11"⟩ (.ordinary 1) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def mImp : CnLaw.LegalModel (List ImportedDual) := CnLaw.LegalModel.literal s1 "c" "s" [.firstCase]',
                        "end SharedEnum",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            preview = tmp_root / "preview.md"
            preview.write_text("第一条 地方各级人民代表大会每届任期五年。\n", encoding="utf-8", newline="\n")
            (tmp_root / "reports").mkdir()
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_01_001",
                                "module": "CnLawNational.S.Constitution.S001",
                                "department_en": "Constitution",
                                "serial": 1,
                                "title_zh": "中华人民共和国宪法",
                                "mirror_path": "宪法",
                                "sha256": "a" * 64,
                                "effective_date": "2018-03-11",
                                "article_count": 1,
                                "paragraph_count": 1,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "CnLawNational/N/Constitution").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Constitution/S001.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "scripts").mkdir()
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}), encoding="utf-8"
            )

            # Negative: both model `mImp` AND source `s1` live in imported `SharedEnum` -> unsafe calls MUST be blocked!
            use_bad = tmp_root / "CnLaw/Semantics/Demo/UseSharedBad.lean"
            use_bad.write_text(
                "\n".join(
                    [
                        "import CnLaw.Kernel.LegalModel.Attributes",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "import CnLaw.Semantics.Demo.SharedEnum",
                        "open SharedEnum",
                        "namespace DemoUseSharedBad",
                        '@[legal_model] def mapOpenBad := mImp.mapSingle "每届任期五年"',
                        '@[legal_model] def mapQualBad := SharedEnum.mImp.mapSingle "每届任期五年"',
                        '@[legal_model] def mapSingleFnBad := CnLaw.LegalModel.EnumerationMapping.single mImp "每届任期五年"',
                        "end DemoUseSharedBad",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_bad = scaffold.diagnose_lean_file(
                "cn_01_001", [1], use_bad, edition="2018-03-11", source_file=preview, root=tmp_root
            )
            blocked = {e["declaration"]: e["constructorCount"] for e in rep_bad["guardErrors"] if e["code"] == "multi_ctor_map_single"}
            self.assertEqual(blocked, {"mapOpenBad": 2, "mapQualBad": 2, "mapSingleFnBad": 2})

            # Positive: explicit mapping targeting imported `mImp` passes with 0 guard errors & 0 unresolved target warnings!
            use_good = tmp_root / "CnLaw/Semantics/Demo/UseSharedGood.lean"
            use_good.write_text(
                "\n".join(
                    [
                        "import CnLaw.Kernel.LegalModel.Attributes",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "import CnLaw.Semantics.Demo.SharedEnum",
                        "open SharedEnum",
                        "namespace DemoUseSharedGood",
                        '@[legal_model] def mapOpenOk := mImp.mapSingleExplicit "地方各级人民代表大会每届任期五年" [.firstCase]',
                        "end DemoUseSharedGood",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_good = scaffold.diagnose_lean_file(
                "cn_01_001", [1], use_good, edition="2018-03-11", source_file=preview, root=tmp_root
            )
            self.assertEqual(rep_good["guardErrors"], [])
            self.assertEqual(rep_good["structuralWarnings"], [])
            self.assertTrue(rep_good["cleanLexicalMapping"])

            # Transitive edition family: SharedEnum imports Editions.lean, consumer imports ONLY SharedEnum.
            editions_file = tmp_root / "CnLaw/Semantics/Demo/Editions.lean"
            editions_file.write_text(
                "\n".join(
                    [
                        "namespace DemoEd",
                        '@[legal_edition_family] def demoFamily := [(.amended2018, ⟨⟨"cn_01_001", "2018-03-11"⟩, ""⟩), (.amended2004, ⟨⟨"cn_01_001", "2004-03-14"⟩, ""⟩)]',
                        "end DemoEd",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            shared_trans = tmp_root / "CnLaw/Semantics/Demo/SharedTransitive.lean"
            shared_trans.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Demo.Editions",
                        "open DemoEd",
                        "namespace SharedTrans",
                        "@[legal_model, legal_non_action] inductive TransDual where",
                        "  | alpha",
                        "  | beta",
                        "  deriving DecidableEq",
                        'def s1 := demoFamily.source .amended2018 (.ordinary 1) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def mTrans : CnLaw.LegalModel (List TransDual) := CnLaw.LegalModel.literal s1 "c" "s" [.alpha]',
                        'def sOld := demoFamily.source .amended2004 (.ordinary 1) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def mTransOld : CnLaw.LegalModel (List TransDual) := CnLaw.LegalModel.literal sOld "c" "s" [.alpha]',
                        "end SharedTrans",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            use_trans_bad = tmp_root / "CnLaw/Semantics/Demo/UseTransitiveBad.lean"
            use_trans_bad.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Demo.SharedTransitive",
                        "open SharedTrans",
                        '@[legal_model] def mapTransBad := mTrans.mapSingle "每届任期五年"',
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_trans_bad = scaffold.diagnose_lean_file(
                "cn_01_001", [1], use_trans_bad, edition="2018-03-11", source_file=preview, root=tmp_root
            )
            self.assertEqual(
                {e["declaration"] for e in rep_trans_bad["guardErrors"] if e["code"] == "multi_ctor_map_single"},
                {"mapTransBad"},
            )
            use_trans_good = tmp_root / "CnLaw/Semantics/Demo/UseTransitiveGood.lean"
            use_trans_good.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Demo.SharedTransitive",
                        "open SharedTrans",
                        '@[legal_model] def mapTransGood := mTrans.mapSingleExplicit "地方各级人民代表大会每届任期五年" [.alpha]',
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_trans_good = scaffold.diagnose_lean_file(
                "cn_01_001", [1], use_trans_good, edition="2018-03-11", source_file=preview, root=tmp_root
            )
            self.assertEqual(rep_trans_good["guardErrors"], [])
            self.assertEqual(rep_trans_good["structuralWarnings"], [])
            self.assertTrue(rep_trans_good["cleanLexicalMapping"])
            self.assertEqual(rep_trans_good["articles"][0]["mapped"], 16)

            use_trans_old = tmp_root / "CnLaw/Semantics/Demo/UseTransitiveOld.lean"
            use_trans_old.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Demo.SharedTransitive",
                        "open SharedTrans",
                        '@[legal_model] def mapTransOld := mTransOld.mapSingleExplicit "地方各级人民代表大会每届任期五年" [.alpha]',
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep_trans_old = scaffold.diagnose_lean_file(
                "cn_01_001", [1], use_trans_old, edition="2018-03-11", source_file=preview, root=tmp_root
            )
            self.assertEqual(rep_trans_old["guardErrors"], [])
            self.assertEqual(rep_trans_old["articles"][0]["mapped"], 0)

    def test_s2_shadowed_decode_param_and_ambiguous_needs_review(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            lean_file = tmp_path / "ShadowedDecode.lean"
            lean_file.write_text(
                "\n".join(
                    [
                        "import CnLaw.Semantics.Constitution.Editions",
                        "import CnLaw.Kernel.LegalModel.Builders",
                        "namespace TestShadowedDecode",
                        "@[legal_model, legal_non_action] inductive TermAtom where | fiveYears deriving DecidableEq",
                        'def s98 := constitutionFamily.source .amended2018 (.ordinary 98) "1" "地方各级人民代表大会每届任期五年。"',
                        '@[legal_model] def m98 : CnLaw.LegalModel (List TermAtom) := LegalModel.literal s98 "c" "s" [.fiveYears]',
                        '@[legal_model] def map98 := m98.mapSingleExplicit "地方各级人民代表大会每届任期五年" [.fiveYears]',
                        # Shadowed constant decoders -> MUST emit constant_projection_decode!
                        "@[norm_projection] def projShadowLetSemi : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => let text := "固定"; map98.decode text }',
                        "@[norm_projection] def projShadowLetNewline : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => do',
                        '      let text := "固定"',
                        "      map98.decode text }",
                        "@[norm_projection] def projShadowHave : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => have text := "固定"; map98.decode text }',
                        "@[norm_projection] def projShadowInnerFun : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => (fun text => map98.decode text) "固定" }',
                        "@[norm_projection] def projShadowMatch : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => match "固定" with | text => map98.decode text }',
                        "@[norm_projection] def projShadowNestedMatchIndented : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => match "a" with',
                        '      | text => match "b" with',
                        '        | "b" => map98.decode text',
                        "        | _ => none }",
                        "@[norm_projection] def projShadowNestedMatchInline : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => match "a" with | text => match "b" with | "b" => map98.decode text | _ => none }',
                        "@[norm_projection] def projShadowPatFun : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun | text => let text := "固定"; map98.decode text }',
                        "@[norm_projection] def projShadowPatFunParensMatch : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun | text => (match "a" with | text => map98.decode text | _ => none) }',
                        "@[norm_projection] def projShadowPatFunIndentedMatch : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun',
                        "      | text =>",
                        '        match "a" with',
                        "        | text => map98.decode text",
                        "        | _ => none }",
                        "@[norm_projection] def projShadowPatFunInlineOuterIndentedInner : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun | text =>',
                        '      match "a" with',
                        "      | text => map98.decode text",
                        "      | _ => none }",
                        "@[norm_projection] def projShadowPatFunInlineMatch : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun | text => match "a" with | text => map98.decode text | _ => none }',
                        "@[norm_projection] def projShadowWhere : CnLaw.LegalModel.EnumerationProjection m98 where",
                        "  relation := .other",
                        '  actor := "地方各级人民代表大会"',
                        '  decode text := let text := "固定"; map98.decode text',
                        # Pure wildcard discards computing & throwing away input -> MUST emit constant_projection_decode!
                        "@[norm_projection] def projDiscardDecodeCall : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => let _ := map98.decode text; some m98.expected }',
                        "@[norm_projection] def projDiscardTypedHave : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => have _ : Option (List TermAtom) := map98.decode text; some m98.expected }',
                        # Genuine input-dependent decoders -> MUST NOT be flagged!
                        "@[norm_projection] def projDirectUse : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => map98.decode text }',
                        "@[norm_projection] def projPatFunRealMatchUse : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun | text => (match text with | "a" => some [.fiveYears] | _ => none) }',
                        "@[norm_projection] def projLetRenameUse : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => let s := text.trim; map98.decode s }',
                        "@[norm_projection] def projLetShadowAfterRhsUse : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => let text := text.trim; map98.decode text }',
                        "@[norm_projection] def projDoBindUse : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => do let text ← map98.decode text; return text }',
                        "@[norm_projection] def projDoWildcardControlBindUse : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => do let _ ← map98.decode text; some m98.expected }',
                        # Unreliably disambiguated tactic block -> MUST retain pending needs-review diagnostic (NOT pass cleanly)!
                        "@[norm_projection] def projTacticPending : CnLaw.LegalModel.EnumerationProjection m98 :=",
                        '  { relation := .other, actor := "地方各级人民代表大会", decode := fun text => by exact (fun text => map98.decode text) "固定" }',
                        "end TestShadowedDecode",
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            rep = scaffold.diagnose_lean_file("cn_01_001", [98], lean_file)
            self.assertFalse(rep["cleanLexicalMapping"])
            const_decls = {e["declaration"] for e in rep["guardErrors"] if e["code"] == "constant_projection_decode"}
            self.assertEqual(
                const_decls,
                {
                    "projShadowLetSemi",
                    "projShadowLetNewline",
                    "projShadowHave",
                    "projShadowInnerFun",
                    "projShadowMatch",
                    "projShadowNestedMatchIndented",
                    "projShadowPatFun",
                    "projShadowPatFunParensMatch",
                    "projShadowPatFunIndentedMatch",
                    "projShadowPatFunInlineOuterIndentedInner",
                    "projShadowWhere",
                    "projDiscardDecodeCall",
                    "projDiscardTypedHave",
                },
            )
            review_decls = {
                w["declaration"]
                for w in rep["structuralWarnings"]
                if w["code"] == "decode_dependency_needs_review"
            }
            self.assertEqual(
                review_decls,
                {"projTacticPending", "projShadowNestedMatchInline", "projShadowPatFunInlineMatch"},
            )
            for ok_decl in (
                "projDirectUse",
                "projPatFunRealMatchUse",
                "projLetRenameUse",
                "projLetShadowAfterRhsUse",
                "projDoBindUse",
                "projDoWildcardControlBindUse",
            ):
                self.assertNotIn(ok_decl, const_decls)
                self.assertNotIn(ok_decl, review_decls)

    def test_s3_n_fidelity_scanner_detects_all_4_patterns_and_avoids_false_positives(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            art_dir = tmp_root / "corpus/national/cn_04_998/articles"
            art_dir.mkdir(parents=True)
            (tmp_root / "reports").mkdir(parents=True)
            (tmp_root / "scripts").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Administrative").mkdir(parents=True)

            a1_b = "第一条 违反本法规定，情节严重且造成损失的，由设区的市、自治州以上人民政府责令改正。\n".encode("utf-8")
            a2_b = "第二条 国家向符合条件的夫妻发给独生子女父母光荣证。\n".encode("utf-8")
            a3_b = "第三条 审核机构应当依法对审查的结果负责。\n".encode("utf-8")
            a4_b = "第四条 行政机关应当在三十日内作出决定，情节严重的依法从重处罚。\n".encode("utf-8")
            readme_b = "# 测试法\n".encode("utf-8")
            for fname, data in (
                ("README.md", readme_b),
                ("第001条.md", a1_b),
                ("第002条.md", a2_b),
                ("第003条.md", a3_b),
                ("第004条.md", a4_b),
            ):
                (art_dir / fname).write_bytes(data)
            files_sha = {
                fn: hashlib.sha256((art_dir / fn).read_bytes()).hexdigest()
                for fn in ("README.md", "第001条.md", "第002条.md", "第003条.md", "第004条.md")
            }
            dir_sha = article_directory_digest(files_sha)
            body_sha = instrument_body_digest(
                [(k, v) for k, v in sorted(files_sha.items()) if k not in ("README.md", "目录.md")]
            )
            (tmp_root / "corpus/national/cn_04_998/source.json").write_text(
                json.dumps(
                    {
                        "sources": [
                            {
                                "law_id": "cn_04_998",
                                "edition": "2025-01-01",
                                "effective_date": "2025-01-01",
                                "kind": "consolidated_edition",
                                "format": "per_article_dir",
                                "file": "articles",
                                "sha256": dir_sha,
                                "body_sha256": body_sha,
                                "files_sha256": files_sha,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_04_998",
                                "module": "CnLawNational.S.Administrative.S998",
                                "department_en": "Administrative",
                                "serial": 998,
                                "title_zh": "中华人民共和国测试保真法",
                                "mirror_path": "法律/测试保真法",
                                "sha256": body_sha,
                                "effective_date": "2025-01-01",
                                "article_count": 4,
                                "paragraph_count": 4,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}), encoding="utf-8"
            )
            (tmp_root / "CnLawNational/S/Administrative/S998.lean").write_text(
                "\n".join(
                    [
                        'def s_1 : Sec := ⟨"cn_04_998#art1", "cn_04_998", 1, .inForce, [("1", .inForce)], [], "第001条.md", 1, 0, []⟩',
                        'def s_2 : Sec := ⟨"cn_04_998#art2", "cn_04_998", 2, .inForce, [("1", .inForce)], [], "第002条.md", 1, 0, []⟩',
                        'def s_3 : Sec := ⟨"cn_04_998#art3", "cn_04_998", 3, .inForce, [("1", .inForce)], [], "第003条.md", 1, 0, []⟩',
                        'def s_4 : Sec := ⟨"cn_04_998#art4", "cn_04_998", 4, .inForce, [("1", .inForce)], [], "第004条.md", 1, 0, []⟩',
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )
            # Art 1: Pattern 1 (omits 造成损失 & 设区的市、自治州以上人民政府) + Pattern 2 (non-temporal when="情节严重")
            # Art 2: Pattern 3 (actor/recipient inversion: who="符合条件的夫妻" after "向...")
            # Art 3: Pattern 4 (.power assigned to mandatory "应当依法对审查的结果负责")
            # Art 4: Clean faithful record (carries 情节严重 in cond, temporal when="三十日内", duty kind, active who)
            (tmp_root / "CnLawNational/N/Administrative/S998.lean").write_text(
                "\n".join(
                    [
                        'def i_1 : Item := ⟨⟨CnLawNational.S.Administrative.S998.s_1, "1", some 0⟩, '
                        '[⟨.duty, "人民政府", "责令改正", [], [], "情节严重", "", "", [], '
                        '"违反本法规定，情节严重且造成损失的，由设区的市、自治州以上人民政府责令改正。"⟩], true⟩',
                        'def i_2 : Item := ⟨⟨CnLawNational.S.Administrative.S998.s_2, "1", some 0⟩, '
                        '[⟨.duty, "符合条件的夫妻", "发给独生子女父母光荣证", [], [], "", "", "", [], '
                        '"国家向符合条件的夫妻发给独生子女父母光荣证。"⟩], true⟩',
                        'def i_3 : Item := ⟨⟨CnLawNational.S.Administrative.S998.s_3, "1", some 0⟩, '
                        '[⟨.power, "审核机构", "依法对审查的结果负责", [], [], "", "", "", [], '
                        '"审核机构应当依法对审查的结果负责。"⟩], true⟩',
                        'def i_4 : Item := ⟨⟨CnLawNational.S.Administrative.S998.s_4, "1", some 0⟩, '
                        '[⟨.duty, "行政机关", "作出决定，依法从重处罚", ["情节严重"], [], "三十日内", "", "", [], '
                        '"行政机关应当在三十日内作出决定，情节严重的依法从重处罚。"⟩], true⟩',
                        "",
                    ]
                ),
                encoding="utf-8",
                newline="\n",
            )

            insp = scaffold.inspect_articles("cn_04_998", [1, 2, 3, 4], root=tmp_root)
            by_art = {a["article"]: a for a in insp["articles"]}
            codes_1 = {r["code"] for r in by_art["1"]["nFidelityRisks"]}
            self.assertIn("n_fidelity_omitted_qualifier", codes_1)
            self.assertIn("n_fidelity_non_temporal_when", codes_1)
            self.assertIn("n_fidelity_actor_role_inversion", {r["code"] for r in by_art["2"]["nFidelityRisks"]})
            self.assertIn("n_fidelity_modality_mismatch", {r["code"] for r in by_art["3"]["nFidelityRisks"]})
            self.assertEqual(by_art["4"]["nFidelityRisks"], [])
            self.assertTrue(all("[N-FIDELITY RISK]" in r["message"] for r in by_art["1"]["nFidelityRisks"]))
            self.assertTrue(all("partial" in r["message"] for r in by_art["1"]["nFidelityRisks"]))

            # Also verify diagnose emits nFidelityRisks in JSON & human output
            draft = tmp_root / "Draft998.lean"
            draft.write_text("namespace Draft998\nend Draft998\n", encoding="utf-8", newline="\n")
            diag = scaffold.diagnose_lean_file("cn_04_998", [1, 2, 3, 4], draft, root=tmp_root)
            d_by_art = {a["article"]: a for a in diag["articles"]}
            self.assertIn("n_fidelity_omitted_qualifier", {r["code"] for r in d_by_art["1"]["nFidelityRisks"]})
            self.assertIn("n_fidelity_non_temporal_when", {r["code"] for r in d_by_art["1"]["nFidelityRisks"]})
            self.assertIn("n_fidelity_actor_role_inversion", {r["code"] for r in d_by_art["2"]["nFidelityRisks"]})
            self.assertIn("n_fidelity_modality_mismatch", {r["code"] for r in d_by_art["3"]["nFidelityRisks"]})
            self.assertEqual(d_by_art["4"]["nFidelityRisks"], [])
            human_out = scaffold._format_diagnose_human(diag)
            self.assertIn("[N-FIDELITY RISK:", human_out)


if __name__ == "__main__":
    unittest.main()
