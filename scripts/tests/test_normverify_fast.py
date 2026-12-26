"""Unit and Lean-integration tests for `scripts/normverify_fast.py` and `.penalty`/`.effect` unlock."""
from __future__ import annotations

import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import sys

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import normverify_fast as nf  # noqa: E402


_LEAN_IMPORT_LINE_RE = re.compile(
    r"^[ \t]*(?:(?:public|private|meta)\s+)*import\s+([^\n]+)",
    re.MULTILINE,
)


def _collect_project_transitive_imports(root: Path, seed_modules: list[str] | set[str]) -> set[str]:
    """Collect transitive project Lean modules under CnLaw/CnLawNational/CnLawNormVerify."""
    from semantic_mutation_check import mask_lean_source

    seen: set[str] = set()
    pending = list(seed_modules)
    while pending:
        mod = pending.pop()
        if mod in seen:
            continue
        seen.add(mod)
        src_path = root.joinpath(*mod.split(".")).with_suffix(".lean")
        if not src_path.is_file():
            continue
        masked = mask_lean_source(src_path.read_text(encoding="utf-8"))
        for match in _LEAN_IMPORT_LINE_RE.finditer(masked):
            for name in match.group(1).split():
                if (
                    name.startswith(("CnLaw.", "CnLawNational.", "CnLawNormVerify."))
                    and all(part.isidentifier() for part in name.split("."))
                    and name not in seen
                ):
                    pending.append(name)
    return seen


def _seed_isolated_lake_cache(source_root: Path, workspace: Path, modules: set[str] | list[str]) -> int:
    """Copy only dependency build artifacts into a standalone `workspace/.lake` (never symlink/hardlink)."""
    src_lake = source_root / ".lake"
    src_build = src_lake / "build"
    if src_lake.is_symlink() or src_build.is_symlink() or not src_build.is_dir():
        return 0
    dst_build = workspace / ".lake/build"
    copied = 0
    for mod in sorted(modules):
        rel = Path(*mod.split("."))
        for tree in ("lib/lean", "ir"):
            src_dir = src_build / tree / rel.parent
            if src_dir.is_symlink() or not src_dir.is_dir():
                continue
            for art in sorted(src_dir.glob(rel.name + ".*"), key=lambda p: p.name):
                if art.is_symlink() or not art.is_file():
                    continue
                dst = dst_build / tree / rel.parent / art.name
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(art, dst)
                copied += 1
    return copied


def _snapshot_lake_state(lake_dir: Path, modules: set[str] | list[str]) -> dict:
    """Capture existence, top-level entries, and (mtime_ns, size, sha256) of dependency artifacts/traces."""
    if not lake_dir.exists() and not lake_dir.is_symlink():
        return {"exists": False, "top": [], "build_top": [], "artifacts": {}}

    def _dir_entries(folder: Path) -> list[tuple[str, bool, bool, int, int]]:
        if not folder.is_dir():
            return []
        rows = []
        for child in sorted(folder.iterdir(), key=lambda p: p.name):
            st = child.lstat()
            is_dir = child.is_dir() and not child.is_symlink()
            rows.append((child.name, is_dir, child.is_symlink(), st.st_mtime_ns, 0 if is_dir else st.st_size))
        return rows

    artifacts: dict[str, tuple[int, int, str]] = {}
    build_dir = lake_dir / "build"
    if build_dir.is_dir():
        for mod in sorted(modules):
            rel = Path(*mod.split("."))
            for tree in ("lib/lean", "ir"):
                art_dir = build_dir / tree / rel.parent
                if not art_dir.is_dir():
                    continue
                for art in sorted(art_dir.glob(rel.name + ".*"), key=lambda p: p.name):
                    if art.is_symlink() or not art.is_file():
                        continue
                    st = art.lstat()
                    rel_key = art.relative_to(lake_dir).as_posix()
                    artifacts[rel_key] = (
                        st.st_mtime_ns,
                        st.st_size,
                        hashlib.sha256(art.read_bytes()).hexdigest(),
                    )
    return {
        "exists": True,
        "top": _dir_entries(lake_dir),
        "build_top": _dir_entries(build_dir),
        "artifacts": artifacts,
    }


class NormVerifyFastUnitTest(unittest.TestCase):
    def test_normalize_module_name_and_reject_invalid(self):
        expected = "CnLaw.Semantics.CivilCommercial.Contracts.PropertyBinding"
        self.assertEqual(nf.normalize_module_name(expected, root=ROOT), expected)
        self.assertEqual(
            nf.normalize_module_name("CnLaw/Semantics/CivilCommercial/Contracts/PropertyBinding.lean", root=ROOT),
            expected,
        )
        self.assertEqual(
            nf.normalize_module_name(r"CnLaw\Semantics\CivilCommercial\Contracts\PropertyBinding.lean", root=ROOT),
            expected,
        )
        abs_path = str(ROOT / "CnLaw/Semantics/CivilCommercial/Contracts/PropertyBinding.lean")
        self.assertEqual(nf.normalize_module_name(abs_path, root=ROOT), expected)

        for bad in (
            "",
            "CnLaw.Kernel.LegalModel",
            "CnLawNormVerify.Adapter",
            "CnLaw.Semantics.DoesNotExist.MissingModule",
            "/tmp/outside_repo.lean",
        ):
            with self.subTest(bad=bad):
                with self.assertRaises(ValueError):
                    nf.normalize_module_name(bad, root=ROOT)

    def test_parse_article_filters(self):
        self.assertIsNone(nf.parse_article_filters(None))
        self.assertIsNone(nf.parse_article_filters([]))
        parsed = nf.parse_article_filters(["65, 66", "17_1", "第十八条之二", "91.03", "第92.01条", "第六十七条", "body"])
        self.assertEqual(
            parsed,
            {
                (65, 0),
                (66, 0),
                (67, 0),
                (17, 1),
                (18, 2),
                ("91.03", 0),
                ("92.01", 0),
                (0, 0),
            },
        )
        for bad in ("-1", "abc", "第零条", "17_1_2"):
            with self.subTest(bad=bad):
                with self.assertRaises(ValueError):
                    nf.parse_article_filters([bad])

    def test_verified_complete_articles_all_modes_and_fail_closed_gates(self):
        _, sources = nf.load_fast_registrations(root=ROOT)
        by_law = {s["law"]: s for s in sources.values()}

        # 1) Dedicated sources.json manifest (Constitution, 143 articles)
        const_arts = nf.verified_complete_articles(by_law["cn_01_001"], root=ROOT)
        self.assertEqual(len(const_arts), 143)

        # 2) Multi-book corpus/manifest.json (Civil Code 8 books, 1,260 articles)
        civil_arts = nf.verified_complete_articles(by_law["cn_03_001"], root=ROOT)
        self.assertEqual(len(civil_arts), 1260)

        # 3) Single-file corpus/manifest.json via law_identity_links (Legislation Law, 120 articles)
        leg_arts = nf.verified_complete_articles(by_law["cn_02_035"], root=ROOT)
        self.assertEqual(len(leg_arts), 120)

        # 4) per_article_dir corpus/manifest.json verified via read_verified_corpus + instrument_body_digest
        self.assertIn("cn_04_026", by_law)
        penalty_law_arts = nf.verified_complete_articles(by_law["cn_04_026"], root=ROOT)
        self.assertEqual(len(penalty_law_arts), 86)

        # 5) Fail-closed: partial nationalLaw excerpts MUST be rejected by completeness gate
        national_catalog = nf._load_national_catalog(ROOT)
        for partial_law, partial_corpus, partial_ed in (
            ("cn_08_001", "criminal_law_general", "2023-12-29"),
            ("cn_03_010", "insurance_law_2015_article_56", "2015-04-24"),
        ):
            meta = national_catalog[partial_law]
            partial_src = {
                "law": partial_law,
                "edition": partial_ed,
                "effective": meta["effective_date"],
                "sha256": meta["sha256"],
                "complete_text": {"manifest": "corpus/manifest.json", "corpus_id": partial_corpus},
            }
            with self.subTest(partial_corpus=partial_corpus):
                with self.assertRaises(ValueError):
                    nf.verified_complete_articles(
                        partial_src,
                        root=ROOT,
                        national_by_id=national_catalog,
                        allow_manifest_autodiscover=False,
                    )

        # 6) Fail-closed: wrong edition, non-nationalLaw, or outside-corpus manifest MUST raise ValueError
        bad_edition = {
            **by_law["cn_02_035"],
            "edition": "1999-01-01",
            "complete_text": {"manifest": "corpus/manifest.json", "corpus_id": "legislation_law"},
        }
        with self.assertRaises(ValueError):
            nf.verified_complete_articles(bad_edition, root=ROOT, allow_manifest_autodiscover=False)

        non_national = {
            **by_law["cn_06_020"],
            "complete_text": {"manifest": "corpus/manifest.json", "corpus_id": "unemployment_insurance_regulation"},
        }
        with self.assertRaises(ValueError):
            nf.verified_complete_articles(non_national, root=ROOT, allow_manifest_autodiscover=False)

        outside_corpus = {
            **by_law["cn_01_001"],
            "complete_text": {"manifest": "../scripts/norm_verify_registrations.json", "file": "x.md"},
        }
        with self.assertRaises(ValueError):
            nf.verified_complete_articles(outside_corpus, root=ROOT, allow_manifest_autodiscover=False)

    def test_registration_shard_loader_and_fail_closed_validation(self):
        base_reg = json.loads((ROOT / "scripts/norm_verify_registrations.json").read_text(encoding="utf-8"))
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            reg_file = tmp_path / "regs.json"
            reg_file.write_text(json.dumps(base_reg, ensure_ascii=False), encoding="utf-8")
            shards_dir = tmp_path / "regs"
            shards_dir.mkdir()

            # Valid concise shard for cn_04_026 (Administrative Penalty Law)
            shard_file = shards_dir / "cn_04_026.json"
            shard_file.write_text(
                json.dumps(
                    {
                        "law": "cn_04_026",
                        "edition": "2021-01-22",
                        "complete_text": {
                            "manifest": "corpus/manifest.json",
                            "corpus_id": "administrative_penalty_law",
                        },
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            _, sources = nf.load_fast_registrations(
                root=ROOT,
                registrations_path=reg_file,
                autodiscover_manifest=False,
            )
            self.assertIn("NormSemanticsPilot.snapshot_cn_04_026", sources)
            entry = sources["NormSemanticsPilot.snapshot_cn_04_026"]
            self.assertEqual(entry["fingerprint"], "CnLawNational.S.Administrative.S026.sha256")
            self.assertEqual(entry["statute"], "CnLawNational.S.Administrative.S026.statute")
            self.assertEqual(entry["owner"], "CnLaw.Generated.Administrative.S026.NormVerify")

            # Reject unknown key in shard
            shard_file.write_text(
                json.dumps({"law": "cn_04_026", "edition": "2021-01-22", "unexpected_key": True}),
                encoding="utf-8",
            )
            with self.assertRaises(ValueError):
                nf.load_fast_registrations(root=ROOT, registrations_path=reg_file, autodiscover_manifest=False)

            # Reject mismatched filename stem
            shard_file.unlink()
            (shards_dir / "wrong_stem.json").write_text(
                json.dumps({"law": "cn_04_026", "edition": "2021-01-22"}),
                encoding="utf-8",
            )
            with self.assertRaises(ValueError):
                nf.load_fast_registrations(root=ROOT, registrations_path=reg_file, autodiscover_manifest=False)

    def test_discover_module_scope_avoids_unrelated_owners(self):
        _, sources = nf.load_fast_registrations(root=ROOT)
        prop_scope = nf.discover_module_scope(
            "CnLaw.Semantics.CivilCommercial.Contracts.PropertyBinding",
            sources,
            root=ROOT,
        )
        self.assertEqual(prop_scope["relevant_laws"], ["cn_03_001"])
        self.assertEqual(prop_scope["direct_edition_owners"], [])
        self.assertEqual(prop_scope["direct_org_owners"], [])
        self.assertTrue({465, 490, 502, 937, 939, 940}.issubset(prop_scope["candidate_article_bases"]))

        const_scope = nf.discover_module_scope(
            "CnLaw.Semantics.Constitution.StateInstitutions.NationalPeopleCongress.StandingCommitteeTerm",
            sources,
            root=ROOT,
        )
        self.assertIn("cn_01_001", const_scope["relevant_laws"])
        self.assertIn("CnLaw.Semantics.Constitution.Editions", const_scope["direct_edition_owners"])

    def test_dedicated_per_article_dir_source_json_envelopes_and_comment_decoy(self):
        import corpus_checksums
        import hashlib
        import statute_catalog

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            law_dir = tmp_root / "corpus/national/cn_99_001"
            articles_dir = law_dir / "articles"
            articles_dir.mkdir(parents=True)

            art1 = "第一条 测试罚则条文。\n".encode("utf-8")
            readme = "# 测试法\n".encode("utf-8")
            (articles_dir / "第001条.md").write_bytes(art1)
            (articles_dir / "README.md").write_bytes(readme)

            files_sha = {
                "第001条.md": hashlib.sha256(art1).hexdigest(),
                "README.md": hashlib.sha256(readme).hexdigest(),
            }
            dir_sha = corpus_checksums.article_directory_digest(files_sha)
            body_sha = statute_catalog.instrument_body_digest([("第001条.md", files_sha["第001条.md"])])
            row = {
                "law_id": "cn_99_001",
                "edition": "2025-01-01",
                "effective_date": "2025-01-01",
                "kind": "consolidated_edition",
                "format": "per_article_dir",
                "file": "articles",
                "files_sha256": files_sha,
                "sha256": dir_sha,
                "body_sha256": body_sha,
            }
            src_spec = {
                "law": "cn_99_001",
                "edition": "2025-01-01",
                "effective": "2025-01-01",
                "sha256": body_sha,
                "complete_text": {
                    "manifest": "corpus/national/cn_99_001/source.json",
                    "file": "articles",
                },
            }

            for envelope in ({"sources": [row]}, [row], row):
                with self.subTest(envelope_type=type(envelope).__name__):
                    (law_dir / "source.json").write_text(json.dumps(envelope, ensure_ascii=False), encoding="utf-8")
                    parsed = nf.verified_complete_articles(
                        src_spec,
                        root=tmp_root,
                        national_by_id={},
                        allow_manifest_autodiscover=False,
                    )
                    self.assertEqual(len(parsed), 1)
                    self.assertEqual(parsed[0].full_text, "测试罚则条文。")

            # Tampered body_sha256 must fail closed
            bad_row = {**row, "body_sha256": "0" * 64}
            (law_dir / "source.json").write_text(json.dumps({"sources": [bad_row]}), encoding="utf-8")
            with self.assertRaises(ValueError):
                nf.verified_complete_articles(
                    src_spec,
                    root=tmp_root,
                    national_by_id={},
                    allow_manifest_autodiscover=False,
                )

            # Nested block-comment decoy with unpaired `"` and domain `.registered time` constructor
            (tmp_root / "reports").mkdir()
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps({"statutes": [], "totals": {"live_statutes": 0}}),
                encoding="utf-8",
            )
            (tmp_root / "corpus/manifest.json").write_text(json.dumps({"corpora": []}), encoding="utf-8")
            sem_file = tmp_root / "CnLaw/Semantics/CivilCommercial/Decoy.lean"
            sem_file.parent.mkdir(parents=True)
            sem_file.write_text(
                '/- outer /- inner unpaired " LawIdentity.registered dynLaw -/ still comment -/\n'
                "inductive MortgageState where | registered (time : Nat)\n"
                "def x := MortgageState.registered 10\n",
                encoding="utf-8",
            )
            fake_sources = {"NormSemanticsPilot.c": {"law": "cn_01_001", "law_aliases": []}}
            scope = nf.discover_module_scope(
                "CnLaw.Semantics.CivilCommercial.Decoy",
                fake_sources,
                root=tmp_root,
            )
            self.assertEqual(scope["relevant_laws"], [])

    def test_incomplete_targets_do_not_disappear_from_fast_status(self):
        row = {"key": ["cn_01_001", "2018", 66, 0], "records": []}
        output = "=== FAST_STAGE:COVERAGE ===\nARTICLE RECORD RESULT " + json.dumps(row) + "\n"
        pending = {"law": "cn_01_001", "edition": "2004", "article": 68, "suffix": 0,
                   "declaration": "missingSnapshot"}
        args = dict(target_mod="CnLaw.Semantics.Test", sources_by_identity={("cn_01_001", "2018"): {"sha256": "0" * 64}},
                    pinned_articles_by_identity={}, national_by_id={})
        with (patch.object(nf.build_norm_verify, "independently_pinned_units", return_value=[]),
              patch.object(nf.build_norm_verify, "full_article_conclusion",
                           return_value={"status": "complete", "mapped": 1, "material": 1, "extracted": 1}),
              patch.object(nf.build_norm_verify, "complete_article_errors", return_value=[])):
            self.assertEqual(nf._parse_combined_driver_output(output, **args)["status"], "complete")
            report = nf._parse_combined_driver_output(output + "PENDING_SNAPSHOT " + json.dumps(pending), **args)
            self.assertEqual(report["status"], "partial")
            self.assertIn("missingSnapshot", nf.format_human_report(report))
            report = nf._parse_combined_driver_output(
                output, article_filters={(66, 0), (66, 1), (999999, 0)}, **args)
            self.assertEqual(report["status"], "partial")
            self.assertEqual(report["missingArticles"], [[66, 1], [999999, 0]])
            self.assertIn("999999", nf.format_human_report(report))

    def test_computed_article_preserves_source_evidence(self):
        for expr in (".ordinary (60 + 6)", "ArticleId.ordinary (60 + 6)", ".ordinary n",
                     ".inserted (n + 1) 1", ".dotted n digits", "ordinary (60 + 6)",
                     "⟨60 + 6, .plain⟩", "ArticleId.mk (60 + 6) .plain", "{ base := 60 + 6 }"):
            with self.subTest(expr=expr):
                self.assertIsNone(nf._candidate_article_bases(expr, {(67, 0)}))
        self.assertEqual(nf._candidate_article_bases(".ordinary 66", {(67, 0)}), {66, 67})

    def test_overlay_refreshes_imports_but_never_builds_reverse_dependents(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            folder = root / "CnLaw/Semantics/Topic"
            folder.mkdir(parents=True)
            owner = "CnLaw.Semantics.Topic.Editions"
            consumer = "CnLaw.Semantics.Topic.Consumer"
            (folder / "Editions.lean").write_text("import CnLaw.Kernel.Basic\n", encoding="utf-8")
            (folder / "Consumer.lean").write_text(f"import {owner}\n", encoding="utf-8")
            self.assertEqual(nf._overlay_dependencies(owner, [owner, "CnLawNormVerify.Adapter"], root),
                             ["CnLaw.Kernel.Basic", "CnLawNormVerify.Adapter"])
            with self.assertRaisesRegex(ValueError, "regular build"):
                nf._overlay_dependencies(owner, [consumer], root)

    def test_overlay_rejects_target_imported_by_the_verifier(self):
        with self.assertRaisesRegex(ValueError, "regular build"):
            nf._overlay_dependencies("CnLaw.Semantics.Shared.ActionVocabulary",
                                     ["CnLawNormVerify.Conformance"], ROOT)

    def test_reject_real_lake_path_as_overlay_before_writing(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lib = root / ".lake/build/lib/lean"
            lib.mkdir(parents=True)
            result = nf.subprocess.CompletedProcess([], 0, stdout=json.dumps({"LEAN_PATH": str(lib)}))
            with patch.object(nf.subprocess, "run", return_value=result):
                with self.assertRaisesRegex(ValueError, "overlay"):
                    nf.resolve_lake_env(root=root, worker_overlay=lib)

    def test_worker_overlay_spine_cow_isolation(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            fake_lake_lib = tmp_path / "lake_lib"
            mod_a_dir = fake_lake_lib / "CnLaw/Semantics/Dept/Topic"
            sibling_dir = fake_lake_lib / "CnLaw/Kernel"
            mod_a_dir.mkdir(parents=True)
            sibling_dir.mkdir(parents=True)

            orig_a = mod_a_dir / "ModA.olean"
            orig_b = mod_a_dir / "ModB.olean"
            orig_k = sibling_dir / "LegalModel.olean"
            orig_a.write_bytes(b"ORIGINAL_A")
            orig_b.write_bytes(b"ORIGINAL_B")
            orig_k.write_bytes(b"ORIGINAL_KERNEL")

            overlay = tmp_path / "worker_1"
            lean_path = f"{overlay}{os.pathsep}{fake_lake_lib}"
            out_a = nf.prepare_worker_overlay_spine(
                "CnLaw.Semantics.Dept.Topic.ModA",
                overlay,
                lean_path,
            )
            self.assertFalse(out_a.exists())
            self.assertFalse(out_a.is_symlink())
            out_a.write_bytes(b"OVERLAID_A")

            # Original .lake file MUST remain untouched; sibling .olean files MUST resolve through overlay
            self.assertEqual(orig_a.read_bytes(), b"ORIGINAL_A")
            self.assertEqual((overlay / "CnLaw/Semantics/Dept/Topic/ModA.olean").read_bytes(), b"OVERLAID_A")
            self.assertEqual((overlay / "CnLaw/Semantics/Dept/Topic/ModB.olean").read_bytes(), b"ORIGINAL_B")
            self.assertEqual((overlay / "CnLaw/Kernel/LegalModel.olean").read_bytes(), b"ORIGINAL_KERNEL")

            # Overlaying a second module in the same overlay directory preserves ModA's overlaid bytes
            out_b = nf.prepare_worker_overlay_spine(
                "CnLaw.Semantics.Dept.Topic.ModB",
                overlay,
                lean_path,
            )
            out_b.write_bytes(b"OVERLAID_B")
            self.assertEqual(orig_b.read_bytes(), b"ORIGINAL_B")
            self.assertEqual((overlay / "CnLaw/Semantics/Dept/Topic/ModA.olean").read_bytes(), b"OVERLAID_A")
            self.assertEqual((overlay / "CnLaw/Semantics/Dept/Topic/ModB.olean").read_bytes(), b"OVERLAID_B")

    def test_combined_driver_includes_registered_catalog_and_all_three_stages(self):
        driver = nf.render_combined_fast_driver(
            target_mod="CnLaw.Semantics.CivilCommercial.Contracts.PropertyBinding",
            eval_modules=["CnLaw.Semantics.CivilCommercial.Contracts.PropertyBinding"],
            driver_imports=[
                "CnLaw.Semantics.CivilCommercial.Contracts.PropertyBinding",
                "CnLawNational.S.CivilCommercial.S001",
                "CnLawNational.N.CivilCommercial.S001",
            ],
            selected_sources=[
                {
                    "declaration": "NormSemanticsPilot.civilCode",
                    "law": "cn_03_001",
                    "edition": "2020-05-28",
                    "effective": "2021-01-01",
                    "items": "CnLawNational.N.CivilCommercial.S001.items",
                    "statute": "CnLawNational.S.CivilCommercial.S001.statute",
                    "fingerprint": "CnLawNational.S.CivilCommercial.S001.sha256",
                    "sha256": "326230a203be22abd8c7f14235a117b80018bbdb9f97288c69f5c0345b9cdbe5",
                }
            ],
            structures_lean="[]",
            complete_sources_lean="[]",
            registered_catalog_lean='[("cn_03_001", "中华人民共和国民法典")]',
            article_filters={(939, 0)},
        )
        self.assertEqual(driver.count("#eval "), 1)
        self.assertIn("auditSemantics", driver)
        self.assertIn('(registeredCatalog := [("cn_03_001", "中华人民共和国民法典")])', driver)
        self.assertIn("(antiBypassAdvisory := false)", driver)
        self.assertIn("discoverNormVerifyFor evalModules", driver)
        self.assertIn("CnLawNormVerify.enumerationProjectionRegressions", driver)
        self.assertIn("CnLawNormVerify.articleRecordCoverage", driver)

    def test_sibling_co_owner_discovery_without_conclusions_and_law_preflight(self):
        import contextlib
        import io

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / "reports").mkdir(parents=True)
            (tmp_root / "scripts/norm_verify_registrations").mkdir(parents=True)
            (tmp_root / "data/semantic_coverage").mkdir(parents=True)
            (tmp_root / "corpus/national/cn_04_888").mkdir(parents=True)
            (tmp_root / "CnLaw/Semantics/Administrative/DemoLaw").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative/S888.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "CnLawNational/N/Administrative/S888.lean").write_text("", encoding="utf-8", newline="\n")

            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_04_888",
                                "module": "CnLawNational.S.Administrative.S888",
                                "department_en": "Administrative",
                                "serial": 888,
                                "title_zh": "中华人民共和国测试示范法",
                                "mirror_path": "法律/测试示范法",
                                "sha256": "a" * 64,
                                "effective_date": "2025-05-01",
                                "article_count": 10,
                                "paragraph_count": 10,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "corpus/manifest.json").write_text(json.dumps({"corpora": []}), encoding="utf-8")
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}), encoding="utf-8"
            )
            # Stale empty conclusions.json!
            (tmp_root / "reports/norm_verify_article_conclusions.json").write_text(
                json.dumps({"schema": 1, "articles": []}), encoding="utf-8"
            )
            (tmp_root / "corpus/national/cn_04_888/articles").mkdir(parents=True)
            (tmp_root / "corpus/national/cn_04_888/articles/第005条.md").write_text(
                "第五条 测试示范法第五条正文。\n", encoding="utf-8", newline="\n"
            )
            (tmp_root / "corpus/national/cn_04_888/articles/第009条.md").write_text(
                "第九条 测试示范法第九条正文。\n", encoding="utf-8", newline="\n"
            )
            (tmp_root / "corpus/national/cn_04_888/source.json").write_text(
                json.dumps(
                    {
                        "sources": [
                            {
                                "law_id": "cn_04_888",
                                "edition": "2024-12-25",
                                "effective_date": "2025-05-01",
                                "kind": "consolidated_edition",
                                "format": "per_article_dir",
                                "file": "articles",
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            # Module A & Module B share cn_04_888 art 5 (via coverage & bindings); Module C covers art 9 with matching edition
            (tmp_root / "CnLaw/Semantics/Administrative/DemoLaw/ModA.lean").write_text(
                '@[legal_source] def s5 := { provision := ⟨.registered "cn_04_888", "2024-12-25", .ordinary 5, "1"⟩, quotation := "" }\n'
                "@[legal_model] def mA : Nat := 1\n"
                "@[norm_projection] def pA := mA\n",
                encoding="utf-8",
                newline="\n",
            )
            (tmp_root / "CnLaw/Semantics/Administrative/DemoLaw/ModB.lean").write_text(
                '@[legal_source] def s5b := { provision := ⟨.registered "cn_04_888", "2024-12-25", .ordinary 5, "1"⟩, quotation := "" }\n'
                "@[legal_model] def mB : Nat := 2\n",
                encoding="utf-8",
                newline="\n",
            )
            (tmp_root / "CnLaw/Semantics/Administrative/DemoLaw/ModC.lean").write_text(
                '@[legal_source] def s9 := { provision := ⟨.registered "cn_04_888", "2024-12-25", .ordinary 9, "1"⟩, quotation := "" }\n'
                "@[legal_model] def mC : Nat := 3\n",
                encoding="utf-8",
                newline="\n",
            )
            (tmp_root / "data/semantic_coverage/demo.json").write_text(
                json.dumps(
                    [
                        {"law_id": "cn_04_888", "article": "5", "module": "CnLaw.Semantics.Administrative.DemoLaw.ModA", "theorem": "tA"},
                        {"law_id": "cn_04_888", "article": "5", "module": "CnLaw.Semantics.Administrative.DemoLaw.ModB", "theorem": "tB"},
                        {"law_id": "cn_04_888", "article": "9", "module": "CnLaw.Semantics.Administrative.DemoLaw.ModC", "theorem": "tC"},
                    ]
                ),
                encoding="utf-8",
            )

            # 1) Co-owner discovery finds ModB even when conclusions.json is completely empty!
            co = nf._co_owners_from_conclusions("CnLaw.Semantics.Administrative.DemoLaw.ModA", root=tmp_root)
            self.assertEqual(co, {"CnLaw.Semantics.Administrative.DemoLaw.ModB"})

            # discover_module_scope exposes BOTH article co_owners and all law_sibling_modules
            fake_sources = {"NormSemanticsPilot.s888": {"law": "cn_04_888", "law_aliases": []}}
            scope = nf.discover_module_scope(
                "CnLaw.Semantics.Administrative.DemoLaw.ModA", fake_sources, root=tmp_root
            )
            self.assertEqual(scope["co_owners"], ["CnLaw.Semantics.Administrative.DemoLaw.ModB"])
            self.assertEqual(
                scope["law_sibling_modules"],
                [
                    "CnLaw.Semantics.Administrative.DemoLaw.ModB",
                    "CnLaw.Semantics.Administrative.DemoLaw.ModC",
                ],
            )

            source_path = tmp_root / "corpus/national/cn_04_888/source.json"
            original = source_path.read_text(encoding="utf-8")
            source = json.loads(original)["sources"][0]
            for label, rows in (
                ("wrong law", [dict(source, law_id="cn_04_999")]),
                ("wrong kind", [dict(source, kind="amendment")]),
                ("ambiguous", [source, source]),
                ("missing", []),
                ("wrong effective", [dict(source, effective="2025-01-01")]),
            ):
                with self.subTest(label=label):
                    source_path.write_text(json.dumps({"sources": rows}), encoding="utf-8")
                    result = nf.run_law_preflight("cn_04_888", root=tmp_root)
                    self.assertEqual(result["status"], "failed", result)
                    self.assertFalse(result["corpusSourcePresent"])
            # Real national manifests use "effective", not the fixture's "effective_date".
            actual = source.copy()
            actual["effective"] = actual.pop("effective_date")
            source_path.write_text(json.dumps([actual]), encoding="utf-8")
            self.assertEqual(nf.run_law_preflight("cn_04_888", root=tmp_root)["status"], "ok")
            source_path.write_text(json.dumps([dict(actual, effective="2025-01-01")]), encoding="utf-8")
            mismatch = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(mismatch["status"], "failed")
            self.assertFalse(mismatch["editionConsistent"])
            source_path.write_text(original, encoding="utf-8")
            # 2) --law-preflight passes cleanly when all 3 modules share uniform edition 2024-12-25
            ok_rep = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(ok_rep["status"], "ok", ok_rep)
            self.assertTrue(ok_rep["editionConsistent"])
            self.assertEqual(ok_rep["observedEditions"], ["2024-12-25"])
            self.assertEqual(ok_rep["scopeArticles"], ["5", "9"])
            self.assertEqual(len(ok_rep["siblingModules"]), 3)
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_888"]), 0)

            # 3) Introducing an edition mismatch in ModC MUST fail --law-preflight with blocking error & CLI exit 1
            (tmp_root / "CnLaw/Semantics/Administrative/DemoLaw/ModC.lean").write_text(
                '@[legal_source] def s9 := { provision := ⟨.registered "cn_04_888", "2025-05-01", .ordinary 9, "1"⟩, quotation := "" }\n'
                "@[legal_model] def mC : Nat := 3\n",
                encoding="utf-8",
                newline="\n",
            )
            bad_rep = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(bad_rep["status"], "failed")
            self.assertFalse(bad_rep["editionConsistent"])
            self.assertTrue(any("Edition mismatch" in e and "ModC" in e for e in bad_rep["errors"]))
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_888"]), 1)

            # 4) Missing corpus/national/<law_id>/source.json MUST fail --law-preflight (both unregistered and registered without complete_text!)
            (tmp_root / "CnLaw/Semantics/Administrative/DemoLaw/ModC.lean").write_text(
                '@[legal_source] def s9 := { provision := ⟨.registered "cn_04_888", "2024-12-25", .ordinary 9, "1"⟩, quotation := "" }\n'
                "@[legal_model] def mC : Nat := 3\n",
                encoding="utf-8",
                newline="\n",
            )
            (tmp_root / "corpus/national/cn_04_888/source.json").unlink()
            missing_rep = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(missing_rep["status"], "failed")
            self.assertTrue(any("Missing verified corpus source" in e for e in missing_rep["errors"]))

            # Registered shard without complete_text and without source.json MUST also fail closed!
            (tmp_root / "scripts/norm_verify_registrations/cn_04_888.json").write_text(
                json.dumps({"law": "cn_04_888", "edition": "2024-12-25"}),
                encoding="utf-8",
            )
            reg_no_corpus = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(reg_no_corpus["status"], "failed")
            self.assertFalse(reg_no_corpus["corpusSourcePresent"])
            self.assertTrue(any("Missing verified corpus source" in e for e in reg_no_corpus["errors"]))
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_888"]), 1)

            # 5) Registered shard WITH complete_text pointing to a missing manifest MUST ALSO fail closed (exit 1)!
            (tmp_root / "scripts/norm_verify_registrations/cn_04_888.json").write_text(
                json.dumps(
                    {
                        "law": "cn_04_888",
                        "edition": "2024-12-25",
                        "complete_text": {
                            "manifest": "corpus/national/cn_04_888/source.json",
                            "file": "articles",
                        },
                    }
                ),
                encoding="utf-8",
            )
            dangling_ct = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(dangling_ct["status"], "failed", dangling_ct)
            self.assertFalse(dangling_ct["corpusSourcePresent"])
            self.assertTrue(any("Missing verified corpus source" in e for e in dangling_ct["errors"]), dangling_ct["errors"])
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_888"]), 1)

            # 6) Valid alternate complete_text source (manifest + non-empty body outside corpus/national/) MUST pass (exit 0)!
            alt_dir = tmp_root / "corpus/alt-history"
            alt_dir.mkdir(parents=True)
            (alt_dir / "sources.json").write_text(
                json.dumps({"sources": [{"law_id": "cn_04_888", "file": "edition-2024.txt"}]}),
                encoding="utf-8",
            )
            (alt_dir / "edition-2024.txt").write_text("第一条 替代来源实文。\n", encoding="utf-8", newline="\n")
            (tmp_root / "scripts/norm_verify_registrations/cn_04_888.json").write_text(
                json.dumps(
                    {
                        "law": "cn_04_888",
                        "edition": "2024-12-25",
                        "complete_text": {
                            "manifest": "corpus/alt-history/sources.json",
                            "file": "edition-2024.txt",
                        },
                    }
                ),
                encoding="utf-8",
            )
            valid_alt = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(valid_alt["status"], "ok", valid_alt)
            self.assertTrue(valid_alt["corpusSourcePresent"])
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_888"]), 0)

            # 7) Valid alternate complete_text via corpus/manifest.json + corpus_id passes when body exists, fails when body missing!
            (tmp_root / "corpus/alt_demo.md").write_text("第一条 清单来源实文。\n", encoding="utf-8", newline="\n")
            (tmp_root / "corpus/manifest.json").write_text(
                json.dumps({"corpora": [{"id": "alt_demo_law", "local_file": "corpus/alt_demo.md"}]}),
                encoding="utf-8",
            )
            (tmp_root / "scripts/norm_verify_registrations/cn_04_888.json").write_text(
                json.dumps(
                    {
                        "law": "cn_04_888",
                        "edition": "2024-12-25",
                        "complete_text": {
                            "manifest": "corpus/manifest.json",
                            "corpus_id": "alt_demo_law",
                        },
                    }
                ),
                encoding="utf-8",
            )
            valid_manifest_ct = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(valid_manifest_ct["status"], "ok", valid_manifest_ct)
            (tmp_root / "corpus/alt_demo.md").unlink()
            broken_manifest_ct = nf.run_law_preflight("cn_04_888", root=tmp_root)
            self.assertEqual(broken_manifest_ct["status"], "failed", broken_manifest_ct)
            self.assertFalse(broken_manifest_ct["corpusSourcePresent"])
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_888"]), 1)

    def test_law_preflight_requires_physical_corpus_body_files(self):
        import contextlib
        import io

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / "reports").mkdir(parents=True)
            (tmp_root / "scripts/norm_verify_registrations").mkdir(parents=True)
            (tmp_root / "data/semantic_coverage").mkdir(parents=True)
            (tmp_root / "corpus/national/cn_04_889").mkdir(parents=True)
            (tmp_root / "CnLaw/Semantics/Administrative/BodyCheck").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative/S889.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "CnLawNational/N/Administrative/S889.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_04_889",
                                "module": "CnLawNational.S.Administrative.S889",
                                "department_en": "Administrative",
                                "serial": 889,
                                "title_zh": "中华人民共和国正文检验法",
                                "mirror_path": "法律/正文检验法",
                                "sha256": "b" * 64,
                                "effective_date": "2025-05-01",
                                "article_count": 2,
                                "paragraph_count": 2,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "corpus/manifest.json").write_text(json.dumps({"corpora": []}), encoding="utf-8")
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}), encoding="utf-8"
            )
            (tmp_root / "CnLaw/Semantics/Administrative/BodyCheck/Rule.lean").write_text(
                '@[legal_source] def s1 := { provision := ⟨.registered "cn_04_889", "2024-12-25", .ordinary 1, "1"⟩, quotation := "" }\n'
                "@[legal_model] def m1 : Nat := 1\n",
                encoding="utf-8",
                newline="\n",
            )
            source_path = tmp_root / "corpus/national/cn_04_889/source.json"
            per_article_meta = {
                "sources": [
                    {
                        "law_id": "cn_04_889",
                        "edition": "2024-12-25",
                        "effective": "2025-05-01",
                        "kind": "consolidated_edition",
                        "format": "per_article_dir",
                        "file": "articles",
                    }
                ]
            }
            source_path.write_text(json.dumps(per_article_meta), encoding="utf-8")

            # 1) source.json present, but articles/ directory is missing -> MUST fail (exit 1)
            missing_dir = nf.run_law_preflight("cn_04_889", root=tmp_root)
            self.assertEqual(missing_dir["status"], "failed", missing_dir)
            self.assertFalse(missing_dir["corpusSourcePresent"])
            self.assertTrue(any("missing corpus body directory" in e for e in missing_dir["errors"]), missing_dir["errors"])
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_889"]), 1)

            # 2) articles/ exists, but is empty (0 files) -> MUST fail (exit 1)
            art_dir = tmp_root / "corpus/national/cn_04_889/articles"
            art_dir.mkdir(parents=True)
            empty_dir = nf.run_law_preflight("cn_04_889", root=tmp_root)
            self.assertEqual(empty_dir["status"], "failed", empty_dir)
            self.assertFalse(empty_dir["corpusSourcePresent"])
            self.assertTrue(any("missing corpus body text" in e for e in empty_dir["errors"]), empty_dir["errors"])
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_889"]), 1)

            # 3) articles/ has only README.md and a blank article file -> still fails
            (art_dir / "README.md").write_text("# 正文检验法\n", encoding="utf-8", newline="\n")
            (art_dir / "第001条.md").write_text("   \n", encoding="utf-8", newline="\n")
            blank_dir = nf.run_law_preflight("cn_04_889", root=tmp_root)
            self.assertEqual(blank_dir["status"], "failed", blank_dir)
            self.assertFalse(blank_dir["corpusSourcePresent"])

            # 4) Supplying real non-empty article body -> passes cleanly (exit 0)
            (art_dir / "第001条.md").write_text("第一条 正文检验法第一条实文。\n", encoding="utf-8", newline="\n")
            ok_dir = nf.run_law_preflight("cn_04_889", root=tmp_root)
            self.assertEqual(ok_dir["status"], "ok", ok_dir)
            self.assertTrue(ok_dir["corpusSourcePresent"])
            with patch.object(nf, "ROOT", tmp_root), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(nf.main(["--law-preflight", "cn_04_889"]), 0)

            # 5) single_md format: missing file -> fail; empty file -> fail; real content -> pass
            single_meta = {
                "sources": [
                    {
                        "law_id": "cn_04_889",
                        "edition": "2024-12-25",
                        "effective": "2025-05-01",
                        "kind": "consolidated_edition",
                        "format": "single_md",
                        "file": "cn_04_889.md",
                    }
                ]
            }
            source_path.write_text(json.dumps(single_meta), encoding="utf-8")
            self.assertEqual(nf.run_law_preflight("cn_04_889", root=tmp_root)["status"], "failed")
            md_path = tmp_root / "corpus/national/cn_04_889/cn_04_889.md"
            md_path.write_text("", encoding="utf-8", newline="\n")
            self.assertEqual(nf.run_law_preflight("cn_04_889", root=tmp_root)["status"], "failed")
            md_path.write_text("第一条 单文件实文。\n", encoding="utf-8", newline="\n")
            self.assertEqual(nf.run_law_preflight("cn_04_889", root=tmp_root)["status"], "ok")

    def test_malformed_coverage_and_leaf_records_emit_explicit_diagnostics(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / "reports").mkdir(parents=True)
            (tmp_root / "scripts/norm_verify_registrations").mkdir(parents=True)
            (tmp_root / "data/semantic_coverage").mkdir(parents=True)
            (tmp_root / "corpus/national/cn_04_890/articles").mkdir(parents=True)
            (tmp_root / "CnLaw/Semantics/Administrative/EvidCheck").mkdir(parents=True)
            (tmp_root / "CnLaw/Generated/Administrative/S890").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/N/Administrative").mkdir(parents=True)
            (tmp_root / "CnLawNational/S/Administrative/S890.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "CnLawNational/N/Administrative/S890.lean").write_text("", encoding="utf-8", newline="\n")
            (tmp_root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_04_890",
                                "module": "CnLawNational.S.Administrative.S890",
                                "department_en": "Administrative",
                                "serial": 890,
                                "title_zh": "中华人民共和国证据诊断法",
                                "mirror_path": "法律/证据诊断法",
                                "sha256": "c" * 64,
                                "effective_date": "2025-05-01",
                                "article_count": 2,
                                "paragraph_count": 2,
                                "is_unnumbered_body": False,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (tmp_root / "corpus/manifest.json").write_text(json.dumps({"corpora": []}), encoding="utf-8")
            (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                json.dumps({"sources": [], "groups": []}), encoding="utf-8"
            )
            (tmp_root / "corpus/national/cn_04_890/articles/第001条.md").write_text(
                "第一条 证据诊断法第一条。\n", encoding="utf-8", newline="\n"
            )
            (tmp_root / "corpus/national/cn_04_890/source.json").write_text(
                json.dumps(
                    [
                        {
                            "law_id": "cn_04_890",
                            "edition": "2024-12-25",
                            "effective": "2025-05-01",
                            "kind": "consolidated_edition",
                            "format": "per_article_dir",
                            "file": "articles",
                        }
                    ]
                ),
                encoding="utf-8",
            )
            mod_a = "CnLaw.Semantics.Administrative.EvidCheck.ModA"
            mod_b = "CnLaw.Semantics.Administrative.EvidCheck.ModB"
            (tmp_root / "CnLaw/Semantics/Administrative/EvidCheck/ModA.lean").write_text(
                '@[legal_source] def s1 := { provision := ⟨.registered "cn_04_890", "2024-12-25", .ordinary 1, "1"⟩, quotation := "" }\n'
                "@[legal_model] def mA : Nat := 1\n",
                encoding="utf-8",
                newline="\n",
            )
            (tmp_root / "CnLaw/Semantics/Administrative/EvidCheck/ModB.lean").write_text(
                '@[legal_source] def s2 := { provision := ⟨.registered "cn_04_890", "2024-12-25", .ordinary 2, "1"⟩, quotation := "" }\n'
                "@[legal_model] def mB : Nat := 2\n",
                encoding="utf-8",
                newline="\n",
            )

            # Negative: malformed coverage shard row + malformed generated leaf records (empty spans, missing owners, bad JSON)
            (tmp_root / "data/semantic_coverage/bad_shard.json").write_text(
                json.dumps([{"law_id": "cn_04_890", "article": "1"}]),  # missing `module`
                encoding="utf-8",
            )
            (tmp_root / "CnLaw/Generated/Administrative/S890/NormVerify.lean").write_text(
                '-- @norm-verify-text-mapping {"key":["cn_04_890","2024-12-25",1,0,"1","引用"],"owners":["'
                + mod_a
                + '","'
                + mod_b
                + '"],"spans":[]}\n'
                '-- @norm-verify-text-mapping {"key":["cn_04_890","2024-12-25",2,0,"1","引用"]}\n'
                "-- @norm-verify-text-mapping {not valid json\n"
                '-- @norm-verify-typed-projection {"key":["cn_04_890","2024-12-25",1,0,"1","引用","List T","enumeration"],"owner":""}\n',
                encoding="utf-8",
                newline="\n",
            )
            fake_sources = {"NormSemanticsPilot.s890": {"law": "cn_04_890", "law_aliases": []}}
            scope_bad = nf.discover_module_scope(mod_a, fake_sources, root=tmp_root)
            # Malformed empty-spans leaf must NOT silently credit ModB as co-owner, and MUST emit explicit diagnostics!
            self.assertEqual(scope_bad["co_owners"], [])
            diag_codes = {d["code"] for d in scope_bad["evidenceDiagnostics"]}
            self.assertIn("missing_or_empty_spans", diag_codes)
            self.assertIn("missing_or_invalid_owners", diag_codes)
            self.assertIn("malformed_json", diag_codes)
            self.assertIn("missing_or_invalid_owner", diag_codes)
            self.assertIn("incomplete_coverage_record", diag_codes)

            # `--no-co-owners` MUST ALSO surface both malformed leaf and coverage diagnostics (never silently drop leaves).
            scope_bad_no_co = nf.discover_module_scope(mod_a, fake_sources, root=tmp_root, include_co_owners=False)
            self.assertEqual(scope_bad_no_co["co_owners"], [])
            diag_codes_no_co = {d["code"] for d in scope_bad_no_co["evidenceDiagnostics"]}
            self.assertTrue(
                {"missing_or_empty_spans", "missing_or_invalid_owners", "malformed_json", "incomplete_coverage_record"}
                <= diag_codes_no_co
            )

            pref_bad = nf.run_law_preflight("cn_04_890", root=tmp_root)
            self.assertEqual(pref_bad["status"], "failed")
            self.assertTrue(len(pref_bad["evidenceDiagnostics"]) >= 5)
            self.assertTrue(any("Coverage/leaf evidence error" in e for e in pref_bad["errors"]))

            # Positive: valid coverage record + valid leaf record with non-empty owners & spans -> passes cleanly
            (tmp_root / "data/semantic_coverage/bad_shard.json").write_text(
                json.dumps([{"law_id": "cn_04_890", "article": "1", "module": mod_a, "theorem": "tA"}]),
                encoding="utf-8",
            )
            (tmp_root / "CnLaw/Generated/Administrative/S890/NormVerify.lean").write_text(
                '-- @norm-verify-text-mapping {"key":["cn_04_890","2024-12-25",1,0,"1","引用"],"owners":["'
                + mod_a
                + '","'
                + mod_b
                + '"],"spans":[[0,2]],"unmappedClauses":[]}\n'
                '-- @norm-verify-typed-projection {"key":["cn_04_890","2024-12-25",1,0,"1","引用","List T","enumeration"],"owner":"'
                + mod_a
                + '"}\n',
                encoding="utf-8",
                newline="\n",
            )
            scope_ok = nf.discover_module_scope(mod_a, fake_sources, root=tmp_root)
            self.assertEqual(scope_ok["co_owners"], [mod_b])
            self.assertEqual(scope_ok["evidenceDiagnostics"], [])
            pref_ok = nf.run_law_preflight("cn_04_890", root=tmp_root)
            self.assertEqual(pref_ok["status"], "ok", pref_ok)
            self.assertEqual(pref_ok["evidenceDiagnostics"], [])
            # format_human_report also renders evidenceDiagnostics clearly when present
            rendered = nf.format_human_report(
                {
                    "module": mod_a,
                    "status": "failed",
                    "elapsedSeconds": 0.1,
                    "conformanceErrors": ["Coverage/leaf evidence error: bad leaf"],
                    "projectionFailures": [],
                    "projections": [],
                    "articles": [],
                    "evidenceDiagnostics": scope_bad["evidenceDiagnostics"],
                }
            )
            self.assertIn("Coverage/Leaf Evidence Diagnostics", rendered)

    def test_isolated_lake_cache_never_mutates_source_lake(self):
        """Seeding a scratch workspace `.lake` must copy standalone artifacts and never symlink or hardlink."""
        dep_mod = "CnLaw.Kernel.LegalModel.Attributes"
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp).resolve()
            source_root = base / "source_root"
            workspace = base / "workspace"
            workspace.mkdir()

            # 1) When source_root/.lake does not exist, seeding is a clean no-op and never creates source_root/.lake.
            source_root.mkdir()
            before_absent = _snapshot_lake_state(source_root / ".lake", [dep_mod])
            self.assertFalse(before_absent["exists"])
            self.assertEqual(_seed_isolated_lake_cache(source_root, workspace, [dep_mod]), 0)
            self.assertFalse((workspace / ".lake").exists())
            self.assertEqual(_snapshot_lake_state(source_root / ".lake", [dep_mod]), before_absent)

            # 2) Populate a realistic source_root/.lake with dependency .olean/.trace/.setup.json artifacts.
            lib_dir = source_root / ".lake/build/lib/lean/CnLaw/Kernel/LegalModel"
            ir_dir = source_root / ".lake/build/ir/CnLaw/Kernel/LegalModel"
            lib_dir.mkdir(parents=True)
            ir_dir.mkdir(parents=True)
            (lib_dir / "Attributes.olean").write_bytes(b"ORIG_OLEAN")
            (lib_dir / "Attributes.olean.hash").write_bytes(b"0123456789abcdef")
            (lib_dir / "Attributes.trace").write_text('{"depHash": 1}\n', encoding="utf-8")
            (ir_dir / "Attributes.setup.json").write_text('{"name": "CnLaw.Kernel.LegalModel.Attributes"}\n', encoding="utf-8")
            (ir_dir / "Attributes.c").write_text("// c\n", encoding="utf-8")

            before_present = _snapshot_lake_state(source_root / ".lake", [dep_mod])
            self.assertTrue(before_present["exists"])
            self.assertEqual(len(before_present["artifacts"]), 5)

            copied = _seed_isolated_lake_cache(source_root, workspace, [dep_mod])
            self.assertEqual(copied, 5)
            self.assertFalse((workspace / ".lake").is_symlink())
            self.assertTrue((workspace / ".lake/build").is_dir())

            # Every copied artifact must be a standalone file (no symlink, no hardlink sharing source inode).
            ws_trace = workspace / ".lake/build/lib/lean/CnLaw/Kernel/LegalModel/Attributes.trace"
            src_trace = lib_dir / "Attributes.trace"
            self.assertFalse(ws_trace.is_symlink())
            self.assertNotEqual(ws_trace.lstat().st_ino, src_trace.lstat().st_ino)
            self.assertEqual(ws_trace.lstat().st_nlink, 1)

            # Simulate `lake build` rewriting dependency .olean/.trace/.setup.json and creating lock/new traces in workspace.
            ws_trace.write_text('{"depHash": 999, "rebuilt": true}\n', encoding="utf-8")
            (workspace / ".lake/build/lib/lean/CnLaw/Kernel/LegalModel/Attributes.olean").write_bytes(b"REBUILT_OLEAN")
            (workspace / ".lake/build/ir/CnLaw/Kernel/LegalModel/Attributes.setup.json").write_text('{"rebuilt": true}\n', encoding="utf-8")
            (workspace / ".lake/lake.lock").write_text("lock\n", encoding="utf-8")

            after_present = _snapshot_lake_state(source_root / ".lake", [dep_mod])
            self.assertEqual(after_present, before_present)
            self.assertEqual(src_trace.read_text(encoding="utf-8"), '{"depHash": 1}\n')
            self.assertEqual((lib_dir / "Attributes.olean").read_bytes(), b"ORIG_OLEAN")
            self.assertFalse((source_root / ".lake/lake.lock").exists())


@unittest.skipUnless(shutil.which("lake"), "Lean/Lake toolchain not on PATH (run via WSL Ubuntu)")
class NormVerifyFastLeanIntegrationTest(unittest.TestCase):
    def test_real_constitution_module_fast_check(self):
        report = nf.run_fast_verification(
            "CnLaw.Semantics.Constitution.StateInstitutions.NationalPeopleCongress.StandingCommitteeTerm",
            root=ROOT,
            articles=["66"],
        )
        self.assertEqual(report["status"], "complete", msg=json.dumps(report, ensure_ascii=False))
        self.assertEqual(report["conformanceErrors"], [])
        self.assertEqual(report["projectionFailures"], [])
        self.assertEqual(report["unmappedSourceSpans"], [])
        self.assertEqual(report["unverifiedSourceSpans"], [])
        self.assertEqual(report["uncheckedRecords"], [])
        self.assertEqual(len(report["articles"]), 1)
        art66 = report["articles"][0]
        self.assertEqual((art66["law"], art66["article"], art66["status"]), ("cn_01_001", 66, "complete"))
        self.assertEqual(art66["mapped"], art66["material"])
        self.assertEqual(art66["extracted"], art66["material"])

        # An unmatched request must not be dropped from the completeness check.
        incomplete = nf.run_fast_verification(report["module"], root=ROOT, articles=["66", "999999"], no_build=True)
        self.assertEqual(incomplete["status"], "partial")
        self.assertEqual(incomplete["missingArticles"], [[999999, 0]])

    def test_real_civil_code_module_fast_check_via_verified_manifest(self):
        report = nf.run_fast_verification(
            "CnLaw.Semantics.CivilCommercial.Contracts.PropertyBinding",
            root=ROOT,
            articles=["939"],
        )
        self.assertEqual(report["status"], "partial", msg=json.dumps(report, ensure_ascii=False))
        self.assertEqual(report["conformanceErrors"], [])
        self.assertEqual(len(report["articles"]), 1)
        art939 = report["articles"][0]
        self.assertEqual((art939["law"], art939["article"]), ("cn_03_001", 939))
        self.assertEqual(art939["mapped"], 9)
        self.assertEqual(art939["extracted"], 0)
        self.assertTrue(len(report["unmappedSourceSpans"]) > 0)
        self.assertTrue(len(report["unverifiedSourceSpans"]) > 0)
        self.assertEqual(len(report["uncheckedRecords"]), 1)

    def test_worker_overlay_penalty_and_effect_projections_pass_and_fail_closed(self):
        def render_fixture(penalty_rel: str, effect_rel: str) -> str:
            return f"""import CnLaw.Kernel.LegalModel.Attributes

namespace CnLaw.Semantics.FastLoopOverlayTestFixture
open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive IncapacityEffectRule where
  | actByPersonWithoutCapacity
  | voidEffect
  deriving DecidableEq, Repr

@[legal_model]
def art144Rule (lacksCivilCapacity : Bool) : List IncapacityEffectRule :=
  if lacksCivilCapacity then [.actByPersonWithoutCapacity, .voidEffect] else []

@[legal_model]
def art144RuleBinding : LegalModel (Bool → List IncapacityEffectRule) :=
  ⟨{{ source := ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 144, "1"⟩,
       "无民事行为能力人实施的民事法律行为无效。"⟩
     methods := [.literal]
     conclusion := "无民事行为能力人实施的民事法律行为无效。"
     scopeNote := "仅用于验证 effect 投影与 prerequisites 默认空列表。" }},
   art144Rule⟩

@[legal_model]
def art144Scope : LegalModel (List IncapacityEffectRule) :=
  ⟨art144RuleBinding.reading, art144Rule true⟩

@[legal_model]
def art144Mapping : EnumerationMapping art144Scope :=
  {{ entries := [
      ("无民事行为能力人实施的民事法律行为", [.actByPersonWithoutCapacity]),
      ("无效", [.voidEffect])
    ] }}

@[norm_projection]
def art144Projection : EnumerationProjection art144Scope :=
  {{ relation := {effect_rel}
    actor := "无民事行为能力人实施的民事法律行为"
    auditModelOmissions := true
    decode := fun text => do
      let subject ← art144Mapping.decode "无民事行为能力人实施的民事法律行为"
      let effect ← art144Mapping.decode text
      return subject ++ effect }}

@[legal_model, legal_non_action]
inductive PledgeLiabilityElement where
  | duringPledgeTerm
  | unauthorizedUseOrDisposal
  | causedPledgorDamage
  | compensationLiability
  deriving DecidableEq, Repr

@[legal_model]
def art431Rule (inTerm unauthorized damaged : Bool) : List PledgeLiabilityElement :=
  if inTerm && unauthorized && damaged then
    [.duringPledgeTerm, .unauthorizedUseOrDisposal, .causedPledgorDamage, .compensationLiability]
  else []

@[legal_model]
def art431RuleBinding : LegalModel (Bool → Bool → Bool → List PledgeLiabilityElement) :=
  ⟨{{ source := ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 431, "1"⟩,
       "质权人在质权存续期间，未经出质人同意，擅自使用、处分质押财产，造成出质人损害的，应当承担赔偿责任。"⟩
     methods := [.literal]
     conclusion := "质权人在质权存续期间擅自使用或处分质押财产致出质人损害的，承担赔偿责任。"
     scopeNote := "仅用于验证 penalty 投影与 worker-overlay 无锁编译。" }},
   art431Rule⟩

@[legal_model]
def art431Scope : LegalModel (List PledgeLiabilityElement) :=
  ⟨art431RuleBinding.reading, art431Rule true true true⟩

@[legal_model]
def art431Mapping : EnumerationMapping art431Scope :=
  {{ entries := [
      ("质权人在质权存续期间", [.duringPledgeTerm]),
      ("未经出质人同意，擅自使用、处分质押财产", [.unauthorizedUseOrDisposal]),
      ("造成出质人损害的", [.causedPledgorDamage]),
      ("应当承担赔偿责任", [.compensationLiability])
    ] }}

@[norm_projection]
def art431Projection : EnumerationProjection art431Scope :=
  {{ relation := {penalty_rel}
    actor := "质权人"
    prerequisites := ["在质权存续期间，未经出质人同意，擅自使用、处分质押财产", "造成出质人损害"]
    proceduralTiming := some "质权存续期间"
    auditModelOmissions := true
    decode := fun text => do
      guard (text == "承担赔偿责任")
      let a ← art431Mapping.decode "质权人在质权存续期间"
      let b ← art431Mapping.decode "未经出质人同意，擅自使用、处分质押财产"
      let c ← art431Mapping.decode "造成出质人损害的"
      let d ← art431Mapping.decode "应当承担赔偿责任"
      return a ++ b ++ c ++ d }}

theorem art144_and_art431_smoke :
    art144Rule true = [.actByPersonWithoutCapacity, .voidEffect] ∧
    art144Rule false = [] ∧
    (art431Rule true true true).length = 4 ∧
    art431Rule true false true = [] := by decide

end CnLaw.Semantics.FastLoopOverlayTestFixture
"""

        # Keep even short-lived *sources* out of the checkout. A concurrent
        # importer scan can enumerate the fixture just before it is removed.
        with tempfile.TemporaryDirectory() as scratch:
            workspace = Path(scratch).resolve() / "project"
            overlay_dir = workspace.parent / "overlay"
            fixture_rel = Path("CnLaw/Semantics/CivilCommercial/Contracts/FastLoopFixture.lean")
            fixture_path = workspace / fixture_rel
            fixture_path.parent.mkdir(parents=True)
            overlay_dir.mkdir()
            for name in ("lakefile.toml", "lake-manifest.json", "lean-toolchain"):
                shutil.copy2(ROOT / name, workspace / name)
            for name in ("CnLaw/Kernel", "CnLaw/Generated", "CnLaw/Semantics/Shared", "CnLawNational", "CnLawNormVerify",
                         "scripts", "reports"):
                nf._link_overlay_entry(ROOT / name, workspace / name)
            # The corpus validator deliberately rejects symlinked directories.
            shutil.copytree(ROOT / "corpus", workspace / "corpus", symlinks=True)

            fixture_mod = ".".join(fixture_rel.with_suffix("").parts)
            fixture_path.write_text(render_fixture(".penalty", ".effect"), encoding="utf-8", newline="\n")

            # Seed an isolated, standalone `workspace/.lake` by copying only transitive dependency
            # artifacts from `ROOT/.lake/build` (never symlinking `workspace/.lake -> ROOT/.lake`).
            seed_roots = [
                "CnLaw.Kernel.LegalModel.Attributes",
                "CnLawNational.S.CivilCommercial.S001",
                "CnLawNational.N.CivilCommercial.S001",
                "CnLawNormVerify.Conformance",
                "CnLawNormVerify.Discovery",
                "CnLawNormVerify.Adapter",
            ]
            dep_closure = _collect_project_transitive_imports(workspace, seed_roots)
            before_root_lake = _snapshot_lake_state(ROOT / ".lake", dep_closure)
            _seed_isolated_lake_cache(ROOT, workspace, dep_closure)
            self.assertFalse((workspace / ".lake").is_symlink())

            # Force a real Lake dependency write inside `workspace/.lake` when seeded from a warm
            # `ROOT/.lake` so this test actively exercises `lake build` writes without mutating `ROOT/.lake`.
            ws_attr_trace = workspace / ".lake/build/lib/lean/CnLaw/Kernel/LegalModel/Attributes.trace"
            if ws_attr_trace.is_file():
                ws_attr_trace.unlink()

            lake_olean = workspace / ".lake/build/lib/lean" / fixture_rel.with_suffix(".olean")
            root_fixture_olean = ROOT / ".lake/build/lib/lean" / fixture_rel.with_suffix(".olean")
            self.assertFalse(lake_olean.exists())
            self.assertFalse(root_fixture_olean.exists())

            # Pass 1: exact `.effect` (Art 144, omitting prerequisites) and `.penalty` (Art 431) -> `complete`!
            report_ok = nf.run_fast_verification(
                fixture_mod,
                root=workspace,
                worker_overlay=overlay_dir,
                include_co_owners=False,
            )
            self.assertEqual(report_ok["status"], "complete", msg=json.dumps(report_ok, ensure_ascii=False))
            self.assertEqual(report_ok["conformanceErrors"], [])
            self.assertEqual(report_ok["projectionFailures"], [])
            self.assertEqual(len(report_ok["projections"]), 2)
            self.assertEqual(
                [(a["article"], a["status"], a["mapped"] == a["material"], a["extracted"] == a["material"])
                 for a in report_ok["articles"]],
                [(144, "complete", True, True), (431, "complete", True, True)],
            )
            # Lake genuinely refreshed `Attributes.trace` inside `workspace/.lake`, never `ROOT/.lake`.
            self.assertTrue(ws_attr_trace.is_file())
            self.assertFalse((workspace / ".lake").is_symlink())
            # Lock-free guarantee: `.lake/build/lib/lean` was NOT written with fixture; `.olean` exists ONLY in overlay_dir
            self.assertFalse(lake_olean.exists())
            self.assertFalse(root_fixture_olean.exists())
            overlay_olean = overlay_dir / fixture_rel.with_suffix(".olean")
            self.assertTrue(overlay_olean.is_file())
            self.assertEqual(_snapshot_lake_state(ROOT / ".lake", dep_closure), before_root_lake)

            # Pass 2: swap `.penalty` and `.effect` -> recompile into SAME overlay -> MUST fail closed!
            fixture_path.write_text(render_fixture(".effect", ".penalty"), encoding="utf-8", newline="\n")
            report_fail = nf.run_fast_verification(
                fixture_mod,
                root=workspace,
                worker_overlay=overlay_dir,
                no_build=True,
                include_co_owners=False,
            )
            self.assertEqual(report_fail["status"], "failed", msg=json.dumps(report_fail, ensure_ascii=False))
            self.assertEqual(len(report_fail["projectionFailures"]), 2)
            for failure in report_fail["projectionFailures"]:
                self.assertFalse(failure["passed"])
                self.assertIn("recordSelectionUnresolved", failure["diagnosis"])
            self.assertFalse(lake_olean.exists())
            self.assertFalse(root_fixture_olean.exists())
            self.assertFalse((ROOT / fixture_rel).exists())
            self.assertEqual(_snapshot_lake_state(ROOT / ".lake", dep_closure), before_root_lake)

    def test_isolated_lake_workspace_preserves_source_root_lake_on_rebuild(self):
        """Real Lake negative control: rebuilding a seeded dependency in scratch never mutates source_root/.lake."""
        dep_mod = "CnLaw.Kernel.Basic"
        with tempfile.TemporaryDirectory() as scratch:
            base = Path(scratch).resolve()
            source_root = base / "source_root"
            workspace = base / "workspace"
            for target in (source_root, workspace):
                target.mkdir()
                for name in ("lakefile.toml", "lake-manifest.json", "lean-toolchain"):
                    shutil.copy2(ROOT / name, target / name)
                for name in ("CnLaw/Kernel", "CnLaw/Generated", "CnLaw/Semantics/Shared", "CnLawNational", "CnLawNormVerify"):
                    nf._link_overlay_entry(ROOT / name, target / name)

            subprocess.run(["lake", "build", dep_mod], cwd=source_root, check=True, capture_output=True)
            before = _snapshot_lake_state(source_root / ".lake", [dep_mod])
            self.assertTrue(before["exists"])
            self.assertIn("build/lib/lean/CnLaw/Kernel/Basic.olean", before["artifacts"])
            self.assertIn("build/lib/lean/CnLaw/Kernel/Basic.trace", before["artifacts"])

            copied = _seed_isolated_lake_cache(source_root, workspace, [dep_mod])
            self.assertGreater(copied, 0)
            self.assertFalse((workspace / ".lake").is_symlink())

            # Force Lake to rewrite Basic.olean and Basic.trace inside workspace/.lake.
            ws_trace = workspace / ".lake/build/lib/lean/CnLaw/Kernel/Basic.trace"
            ws_olean = workspace / ".lake/build/lib/lean/CnLaw/Kernel/Basic.olean"
            ws_trace.unlink()
            ws_olean.unlink()
            subprocess.run(["lake", "build", dep_mod], cwd=workspace, check=True, capture_output=True)
            self.assertTrue(ws_trace.is_file())
            self.assertTrue(ws_olean.is_file())

            # source_root/.lake MUST have identical mtime_ns, size, and SHA-256 on every artifact/trace.
            after = _snapshot_lake_state(source_root / ".lake", [dep_mod])
            self.assertEqual(after, before)


if __name__ == "__main__":
    unittest.main()
