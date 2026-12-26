"""Scale-architecture regression tests for NormVerify sharding, batching, and per-law caching."""

from __future__ import annotations

import contextlib
from copy import deepcopy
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

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from generation import build_norm_verify as nv
import sync_registry


CIVIL_CODE_CORPUS_IDS = [
    "civil_code_general",
    "civil_code_property",
    "civil_code_contracts",
    "civil_code_personality",
    "civil_code_family",
    "civil_code_succession",
    "civil_code_tort",
    "civil_code_supplementary",
]


class NormVerifyShardingTest(unittest.TestCase):
    def _base_registrations(self) -> dict:
        return json.loads(nv.REGISTRATIONS.read_text(encoding="utf-8"))

    def test_load_registrations_auto_derives_per_statute_shard_and_validates_fail_closed(self) -> None:
        base = self._base_registrations()
        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            reg_path = tmp_dir / "norm_verify_registrations.json"
            shards_dir = tmp_dir / "norm_verify_registrations"
            shards_dir.mkdir()
            reg_path.write_text(json.dumps(base, ensure_ascii=False), encoding="utf-8")

            # Minimal shard: edition auto-derived from corpus/manifest.json (2021-01-22, NOT effective 2021-07-15),
            # dot-qualified declaration, .sha256 skeleton symbol, and per-statute generated owner.
            shard = {
                "law": "cn_04_026",
                "complete_text": {
                    "manifest": "corpus/manifest.json",
                    "corpus_id": "administrative_penalty_law",
                },
                "models": ["CnLaw.Semantics.Administrative.Penalty.Demo"],
            }
            shard_file = shards_dir / "cn_04_026.json"
            shard_file.write_text(json.dumps(shard, ensure_ascii=False), encoding="utf-8")

            merged = nv._load_registrations_inline(reg_path, root=nv.ROOT)
            added = next(s for s in merged["sources"] if s["law"] == "cn_04_026")
            self.assertEqual(added["declaration"], "NormSemanticsPilot.snapshot_cn_04_026")
            self.assertEqual(added["edition"], "2021-01-22")
            self.assertEqual(added["effective"], "2021-07-15")
            self.assertEqual(added["statute"], "CnLawNational.S.Administrative.S026.statute")
            self.assertEqual(added["fingerprint"], "CnLawNational.S.Administrative.S026.sha256")
            self.assertEqual(added["items"], "CnLawNational.N.Administrative.S026.items")
            self.assertEqual(added["owner"], "CnLaw.Generated.Administrative.S026.NormVerify")

            group = next(g for g in merged["groups"] if g["module"] == added["owner"])
            self.assertEqual(group["sources"], ["NormSemanticsPilot.snapshot_cn_04_026"])
            self.assertEqual(group["imports"], ["CnLaw.Semantics.Administrative.Penalty.Demo"])

            # Validated against live CnLawNational.S / CnLawNational.N modules
            sources = nv.registered_sources(nv.with_validity_snapshots(merged))
            self.assertIn("NormSemanticsPilot.snapshot_cn_04_026", sources)

            # Historical shard for the same law defaults to the exact same per-statute owner (#23 item 1)
            hist_shard = {
                "law": "cn_04_026",
                "edition": "2017-09-01",
                "effective": "2018-01-01",
                "sha256": added["sha256"],
                "statute": added["statute"],
                "fingerprint": added["fingerprint"],
                "items": added["items"],
            }
            hist_file = shards_dir / "cn_04_026__2017-09-01.json"
            hist_file.write_text(json.dumps(hist_shard, ensure_ascii=False), encoding="utf-8")
            merged_hist = nv._load_registrations_inline(reg_path, root=nv.ROOT)
            owners = {s["owner"] for s in merged_hist["sources"] if s["law"] == "cn_04_026"}
            self.assertEqual(owners, {"CnLaw.Generated.Administrative.S026.NormVerify"})
            hist_file.unlink()

            # Hermetic custom --registrations file without sibling directory ignores repo shards
            hermetic = tmp_dir / "isolated_regs.json"
            hermetic.write_text(json.dumps(base, ensure_ascii=False), encoding="utf-8")
            self.assertEqual(len(nv._load_registrations_inline(hermetic, root=nv.ROOT)["sources"]), len(base["sources"]))

            # Fail-closed rejections
            bad_cases = [
                ("cn_04_026.json", {**shard, "unexpected": 1}, "Unknown keys"),
                ("cn_99_999.json", shard, "must match cn_04_026.json"),
                ("cn_02_008.json", {"law": "cn_02_008"}, "missing required 'edition'"),
                ("cn_04_026.json", {**shard, "declaration": "dotless_name"}, "Invalid Lean declaration"),
                ("cn_04_026.json", {**shard, "sha256": "0" * 64}, "does not match national catalog"),
                ("cn_04_026.json", {**shard, "fingerprint": "CnLawNational.S.Administrative.S026.fingerprint"}, "does not match national catalog"),
                ("cn_01_001.json", {"law": "cn_01_001", "edition": "2018-03-11"}, "Duplicate \\(law, edition\\)"),
            ]
            for filename, payload, pattern in bad_cases:
                with self.subTest(filename=filename, pattern=pattern):
                    for existing in shards_dir.glob("*.json"):
                        existing.unlink()
                    (shards_dir / filename).write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
                    with self.assertRaisesRegex(ValueError, pattern):
                        nv._load_registrations_inline(reg_path, root=nv.ROOT)

    def test_complete_source_articles_supports_all_three_modes_and_rejects_partial_excerpts(self) -> None:
        index_by_law = {m["law_id"]: m for m in nv.load_national_index()}

        # Mode 2a: single_md corpus_id (Legislation Law cn_02_035, 120 articles)
        leg_meta = index_by_law["cn_02_035"]
        leg_source = {
            "law": "cn_02_035",
            "edition": "2023-03-13",
            "effective": leg_meta["effective_date"],
            "sha256": leg_meta["sha256"],
            "complete_text": {"manifest": "corpus/manifest.json", "corpus_id": "legislation_law"},
        }
        leg_articles = nv._complete_source_articles_inline(leg_source, nv.ROOT)
        self.assertEqual(len(leg_articles), 120)

        # Mode 2b: per_article_dir corpus_id (Administrative Penalty Law cn_04_026, 86 articles)
        pen_meta = index_by_law["cn_04_026"]
        pen_source = {
            "law": "cn_04_026",
            "edition": "2021-01-22",
            "effective": pen_meta["effective_date"],
            "sha256": pen_meta["sha256"],
            "complete_text": {"manifest": "corpus/manifest.json", "corpus_id": "administrative_penalty_law"},
        }
        pen_articles = nv._complete_source_articles_inline(pen_source, nv.ROOT)
        self.assertEqual(len(pen_articles), 86)
        self.assertTrue(all(a.source_file.startswith("corpus/") for a in pen_articles))

        # Mode 3: multi-book corpus_ids (Civil Code cn_03_001, 1,260 articles; unblocks Art. 939)
        civ_meta = index_by_law["cn_03_001"]
        civ_source = {
            "law": "cn_03_001",
            "edition": "2020-05-28",
            "effective": civ_meta["effective_date"],
            "sha256": civ_meta["sha256"],
            "complete_text": {"manifest": "corpus/manifest.json", "corpus_ids": CIVIL_CODE_CORPUS_IDS},
        }
        civ_articles = nv._complete_source_articles_inline(civ_source, nv.ROOT)
        self.assertEqual(len(civ_articles), 1260)
        units_939 = nv.independently_pinned_units(civ_source, 939, 0, parsed_articles=civ_articles)
        self.assertIn("物业服务合同", units_939["0"])

        # Fail-closed rejection of partial nationalLaw excerpts in corpus/manifest.json
        crim_meta = index_by_law["cn_08_001"]
        partial_crim = {
            "law": "cn_08_001",
            "edition": "2023-12-29",
            "effective": crim_meta["effective_date"],
            "sha256": crim_meta["sha256"],
            "complete_text": {"manifest": "corpus/manifest.json", "corpus_id": "criminal_law_general"},
        }
        with self.assertRaisesRegex(ValueError, "Incomplete|date mismatch"):
            nv._complete_source_articles_inline(partial_crim, nv.ROOT)

        ins_meta = index_by_law["cn_03_015"]
        partial_ins = {
            "law": "cn_03_015",
            "edition": "2015-04-24",
            "effective": ins_meta["effective_date"],
            "sha256": ins_meta["sha256"],
            "complete_text": {"manifest": "corpus/manifest.json", "corpus_id": "insurance_law_2015_article_56"},
        }
        with self.assertRaisesRegex(ValueError, "does not start at article 1|Incomplete|date mismatch"):
            nv._complete_source_articles_inline(partial_ins, nv.ROOT)

    def test_attach_reviewed_law_aliases_supports_per_article_dir_and_rejects_tampering(self) -> None:
        from corpus_checksums import article_directory_digest

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            art_dir = root / "corpus/demo_law"
            art_dir.mkdir(parents=True)
            art1 = "第一条 测试条文。\n".encode("utf-8")
            (art_dir / "第一条.md").write_bytes(art1)
            pins = {"第一条.md": hashlib.sha256(art1).hexdigest()}
            dir_sha = article_directory_digest(pins)
            corpora = [{
                "id": "demo_law",
                "local_file": "corpus/demo_law",
                "format": "per_article_dir",
                "title_zh": "测试法",
                "amended_date": "2021-01-22",
                "effective_date": "2021-07-15",
                "sha256": dir_sha,
                "files_sha256": pins,
            }]
            index = [{
                "law_id": "cn_99_001",
                "title_zh": "测试法",
                "effective_date": "2021-07-15",
                "sha256": "a" * 64,
            }]
            sources = {"snap": {
                "law": "cn_99_001",
                "edition": "2021-01-22",
                "effective": "2021-07-15",
                "sha256": "a" * 64,
            }}
            links = [{"corpus_id": "demo_law", "national_law_id": "cn_99_001", "source": "https://npc.gov.cn/demo"}]
            linked = nv.attach_reviewed_law_aliases(sources, corpora=corpora, index=index, links=links, root=root)
            self.assertEqual(linked["snap"]["law_aliases"], ["demo_law"])

            # Tampering with an article inside per_article_dir raises ValueError mentioning 'digest'
            (art_dir / "第一条.md").write_bytes("第一条 篡改。\n".encode("utf-8"))
            with self.assertRaisesRegex(ValueError, "digest"):
                nv.attach_reviewed_law_aliases(sources, corpora=corpora, index=index, links=links, root=root)

    def test_per_statute_owner_rendering_topic_isolation_and_sync_aggregate(self) -> None:
        base = self._base_registrations()
        index_by_law = {m["law_id"]: m for m in nv.load_national_index()}
        meta = index_by_law["cn_04_026"]
        per_law_owner = "CnLaw.Generated.Administrative.S026.NormVerify"
        regs = deepcopy(base)
        regs["sources"].append({
            "declaration": "NormSemanticsPilot.snapshot_cn_04_026",
            "owner": per_law_owner,
            "law": "cn_04_026",
            "edition": "2021-01-22",
            "effective": meta["effective_date"],
            "items": "CnLawNational.N.Administrative.S026.items",
            "statute": "CnLawNational.S.Administrative.S026.statute",
            "fingerprint": "CnLawNational.S.Administrative.S026.sha256",
            "sha256": meta["sha256"],
        })
        regs["groups"].append({
            "module": per_law_owner,
            "imports": [],
            "sources": ["NormSemanticsPilot.snapshot_cn_04_026"],
            "witnesses": [],
            "checks": [],
        })

        # resolve_discovered routes projection checks to the per-statute generated leaf owner
        binding = {
            "declaration": "CnLaw.Semantics.Administrative.Penalty.Demo.rule1",
            "module": "CnLaw.Semantics.Administrative.Penalty.Demo",
            "directModel": True,
            "registration": "registered",
            "law": "cn_04_026",
            "title": meta["title_zh"],
            "edition": "2021-01-22",
            "article": 1,
            "suffix": 0,
            "paragraph": "1",
            "kind": "scope",
            "quotation": "测试",
            "meaningType": "List Nat",
            "models": ["CnLaw.Semantics.Administrative.Penalty.Demo.rule1"],
            "enumerationProjections": ["CnLaw.Semantics.Administrative.Penalty.Demo.proj1"],
        }
        expanded = nv.with_validity_snapshots(regs)
        sources = nv.registered_sources(expanded)
        with contextlib.redirect_stdout(io.StringIO()):
            discovered = nv.resolve_discovered([binding], sources, expanded)
        self.assertIn(per_law_owner, discovered)
        self.assertEqual(discovered[per_law_owner][0]["ownerImport"], binding["module"])

        with tempfile.TemporaryDirectory() as req_tmp:
            req_file = Path(req_tmp) / "required.json"
            req_file.write_text(
                json.dumps([discovered[per_law_owner][0]], ensure_ascii=False),
                encoding="utf-8",
            )
            with patch.object(nv, "REQUIRED_REGRESSIONS", req_file), \
                    contextlib.redirect_stdout(io.StringIO()):
                outputs = nv.render(regs, bindings=[binding])
        leaf_rel = Path("CnLaw/Generated/Administrative/S026/NormVerify.lean")
        self.assertIn(nv.ROOT / leaf_rel, outputs)
        self.assertIn("def NormSemanticsPilot.snapshot_cn_04_026", outputs[nv.ROOT / leaf_rel])
        self.assertIn(f"import {per_law_owner}", outputs[nv.OUTPUT])

        # Test topic-isolated --check --base, --prune, and zero-Lean --sync-aggregate in a temp root
        with tempfile.TemporaryDirectory() as tmp:
            temp_root = Path(tmp)
            remapped = {
                temp_root / path.relative_to(nv.ROOT): content
                for path, content in outputs.items()
            }
            agg_path = temp_root / "CnLaw/Generated/NormVerify.lean"
            base_agg = "\n".join(nv.HEADER + ["import CnLaw.Generated.Constitution.NormVerify", ""]) + "\n"

            with contextlib.redirect_stdout(io.StringIO()):
                nv.check_or_write_outputs(remapped, check=False, root=temp_root)

            # Overwrite aggregate with base version to simulate a topic PR avoiding the aggregate hotspot
            agg_path.write_text(base_agg, encoding="utf-8", newline="\n")

            # Without --base, strict check rejects stale aggregate
            with self.assertRaisesRegex(SystemExit, "Stale NormVerify module"):
                nv.check_or_write_outputs(remapped, check=True, base=None, root=temp_root)

            # With --base matching base:CnLaw/Generated/NormVerify.lean, topic-isolated check passes!
            git_show_ok = subprocess.CompletedProcess([], 0, stdout=base_agg, stderr="")
            with patch.object(nv.subprocess, "run", return_value=git_show_ok), \
                    contextlib.redirect_stdout(io.StringIO()) as out:
                nv.check_or_write_outputs(remapped, check=True, base="origin/main", root=temp_root)
            self.assertIn("topic-isolated aggregate unchanged from base", out.getvalue())

            # Stale leaf STILL fails closed even when --base is provided!
            temp_leaf = temp_root / leaf_rel
            saved_leaf = temp_leaf.read_text(encoding="utf-8")
            temp_leaf.write_text(saved_leaf + "-- stale\n", encoding="utf-8")
            with patch.object(nv.subprocess, "run", return_value=git_show_ok):
                with self.assertRaisesRegex(SystemExit, "Stale NormVerify module"):
                    nv.check_or_write_outputs(remapped, check=True, base="origin/main", root=temp_root)
            temp_leaf.write_text(saved_leaf, encoding="utf-8")

            # Pure-Python zero-Lean sync_aggregate restores the exact full aggregate without calling lake!
            with patch.object(nv.subprocess, "run", side_effect=AssertionError("lake must not run")), \
                    contextlib.redirect_stdout(io.StringIO()):
                nv.sync_aggregate(regs, check=False, root=temp_root)
            self.assertEqual(agg_path.read_text(encoding="utf-8"), remapped[agg_path])

            # --prune removes obsolete nested leaf and cleans up empty S026 directory
            obsolete = temp_root / "CnLaw/Generated/Administrative/S999/NormVerify.lean"
            obsolete.parent.mkdir(parents=True)
            obsolete.write_text("\n".join(nv.HEADER + [""]), encoding="utf-8")
            with contextlib.redirect_stdout(io.StringIO()):
                nv.check_or_write_outputs(remapped, check=False, prune=True, root=temp_root)
            self.assertFalse(obsolete.exists())
            self.assertFalse(obsolete.parent.exists())

    def test_per_law_verifier_scoping_base_union_and_affected_generated(self) -> None:
        regs = self._base_registrations()
        # Per-law changes stay O(1 law)
        self.assertEqual(
            nv.classify_verifier_changes({"scripts/norm_verify_registrations/cn_04_026.json"}, regs["sources"]),
            (False, {"cn_04_026"}),
        )
        self.assertEqual(
            nv.classify_verifier_changes({"corpus/national/cn_02_001/source.json"}, regs["sources"]),
            (False, {"cn_02_001"}),
        )
        self.assertEqual(
            nv.classify_verifier_changes({"CnLawNational/N/Administrative/S026/Part001.lean"}, regs["sources"]),
            (False, {"cn_04_026"}),
        )
        # Global verifier changes trigger global recheck
        self.assertEqual(
            nv.classify_verifier_changes({"CnLawNormVerify/Adapter.lean"}, regs["sources"]),
            (True, set()),
        )
        self.assertEqual(
            nv.classify_verifier_changes({"scripts/norm_verify_witnesses.lean"}, regs["sources"]),
            (True, set()),
        )

        # verify_complete_articles on a per-law shard ONLY rechecks that law's confirmed owners!
        owner_const = "CnLaw.Semantics.Constitution.Confirmed"
        owner_pen = "CnLaw.Semantics.Administrative.Confirmed"
        previous = {"articles": [
            {"law": "cn_01_001", "status": "complete", "owners": [owner_const]},
            {"law": "cn_04_026", "status": "complete", "owners": [owner_pen]},
        ]}
        baseline = subprocess.CompletedProcess([], 0, stdout=json.dumps(previous))
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for mod in (owner_const, owner_pen):
                p = root.joinpath(*mod.split(".")).with_suffix(".lean")
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_text("-- fixture\n", encoding="utf-8")
            with patch.object(nv, "ROOT", root), \
                    patch("verification.check_semantics_conformance.changed_modules", return_value=[]), \
                    patch.object(nv.subprocess, "check_output", return_value=b"scripts/norm_verify_registrations/cn_04_026.json\0"), \
                    patch.object(nv.subprocess, "run", return_value=baseline), \
                    patch.object(nv, "with_validity_snapshots", return_value={}), \
                    patch.object(nv, "registered_sources", return_value={}), \
                    patch.object(nv, "discover_bindings", side_effect=StopIteration) as discover, \
                    contextlib.redirect_stdout(io.StringIO()):
                with self.assertRaises(StopIteration):
                    nv.verify_complete_articles({}, "base")
                discover.assert_called_once_with({}, extra_modules=[owner_pen])

        # Base-union for scoped_laws (#23 item 4): deleted Law A in HEAD is still retained from base!
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            mod_name = "CnLaw.Semantics.Demo.Moved"
            mod_file = root / "CnLaw/Semantics/Demo/Moved.lean"
            mod_file.parent.mkdir(parents=True)
            # HEAD mentions cn_04_026 in code (plus domain constructor `.registered 20` which must NOT false-positive)
            mod_file.write_text(
                'def p := Provision.mk (.registered "cn_04_026") "2021-01-22" (.ordinary 1) "1"\n'
                "def r := MyPriority.registered 20 -- LawIdentity.registered ignored_in_comment\n",
                encoding="utf-8",
            )
            sources = {
                "s1": {"law": "cn_01_001", "law_aliases": []},
                "s2": {"law": "cn_04_026", "law_aliases": []},
            }
            base_show = subprocess.CompletedProcess([], 0, stdout='def old := Provision.mk (.registered "cn_01_001")\n', stderr="")
            with patch.object(nv.subprocess, "run", return_value=base_show):
                scoped = nv.compute_incremental_scoped_laws(
                    {mod_name},
                    sources,
                    base="base-sha",
                    root=root,
                    previous_projections=[{"owner": mod_name, "key": ["cn_03_001", "2020-05-28"]}],
                )
            self.assertEqual(scoped, {"cn_04_026", "cn_01_001", "cn_03_001"})

            # The removed dynamic expression exists only on the base side.
            base_show.stdout = (
                "import CnLaw.Kernel.Edition\n"
                "def ref (s k : String) : CnLaw.Edition.Reference := let t := s; ⟨t, k⟩\n"
            )
            with patch.object(nv.subprocess, "run", return_value=base_show):
                self.assertIsNone(nv.compute_incremental_scoped_laws(
                    {mod_name}, sources, base="base-sha", root=root,
                ))

            # Non-literal LawIdentity.registered triggers fail-closed None fallback (#23 item 3)
            mod_file.write_text("def dyn (id : String) := LawIdentity.registered id\n", encoding="utf-8")
            self.assertIsNone(nv._referenced_laws_in_closure({mod_name}, sources, root=root))

        # A law-specific change also affects other groups consuming its snapshot.
        with patch.object(nv.subprocess, "check_output", return_value=b"README.md\0"):
            self.assertEqual(nv.affected_generated_modules(regs, "base"), [])
        for path in (b"scripts/norm_verify_registrations/cn_01_001.json",
                     b"CnLawNational/N/Constitution/S001/Part002.lean"):
            with self.subTest(path=path), patch.object(nv.subprocess, "check_output", return_value=path + b"\0"):
                self.assertLessEqual({
                    "CnLaw.Generated.Constitution.NormVerify",
                    "CnLaw.Generated.Constitutional.NormVerify",
                }, set(nv.affected_generated_modules(regs, "base")))

    def test_explicit_import_then_snapshot_consumer_without_unrelated_groups(self) -> None:
        modules = [f"CnLaw.Generated.{name}.NormVerify" for name in ("A", "B", "C", "D")]
        a, b, c, d = modules
        fixture = {"groups": [
            {"module": a},
            {"module": b, "imports": [a], "sources": ["b"]},
            {"module": c, "sources": ["b"]},
            {"module": d},
        ]}
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for module in modules:
                path = root.joinpath(*module.split(".")).with_suffix(".lean")
                path.parent.mkdir(parents=True)
                path.touch()
            with patch.object(nv, "with_validity_snapshots", return_value=fixture), \
                    patch.object(nv, "registered_sources", return_value={"b": {"owner": b}}), \
                    patch.object(nv.subprocess, "check_output", return_value=b"CnLaw/Generated/A/NormVerify.lean\0"):
                self.assertEqual(nv.affected_generated_modules(fixture, "base", root=root), [a, b, c])

    def test_batched_discovery_seen_modules_deduplication_matches_monolithic_exactly(self) -> None:
        # Shared helper module emits MULTIPLE records and appears in both batch 0 and batch 1 environments.
        shared_records = [
            {"module": "CnLaw.Semantics.Shared.Orgs", "declaration": "Orgs.TypeA", "kind": "model_type"},
            {"module": "CnLaw.Semantics.Shared.Orgs", "declaration": "Orgs.orgModel", "kind": "model"},
        ]
        mod_a_records = [
            {
                "module": "CnLaw.Semantics.DeptA.ModA",
                "declaration": "DeptA.ModA.m1",
                "kind": "value",
                "directModel": True,
                "registration": "registered",
                "law": "cn_01_001",
                "title": "",
                "edition": "2018-03-11",
                "article": 1,
                "suffix": 0,
                "paragraph": "1",
                "quotation": "甲。",
                "reading": "declared",
                "models": ["Orgs.orgModel"],
                "coveredModels": ["Orgs.orgModel"],
                "modelTypes": ["Orgs.TypeA"],
            }
        ]
        mod_b_records = [
            {
                "module": "CnLaw.Semantics.DeptB.ModB",
                "declaration": "DeptB.ModB.m2",
                "kind": "value",
                "directModel": True,
                "registration": "registered",
                "law": "cn_03_001",
                "title": "",
                "edition": "2020-05-28",
                "article": 1,
                "suffix": 0,
                "paragraph": "1",
                "quotation": "乙。",
                "reading": "declared",
                "models": ["Orgs.orgModel"],
                "coveredModels": ["Orgs.orgModel"],
                "modelTypes": ["Orgs.TypeA"],
            }
        ]
        by_import = {
            "CnLaw.Semantics.DeptA.ModA": shared_records + mod_a_records,
            "CnLaw.Semantics.DeptB.ModB": shared_records + mod_b_records,
            "CnLaw.Semantics.Shared.Orgs": shared_records,
        }

        def fake_subprocess_run(cmd, **kwargs):
            if cmd[:2] == ["lake", "build"]:
                return subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")
            driver_text = Path(cmd[-1]).read_text(encoding="utf-8")
            imported = [
                line.removeprefix("import ").strip()
                for line in driver_text.splitlines()
                if line.startswith("import CnLaw.Semantics.")
            ]
            emitted = []
            seen_in_env = set()
            for mod in imported:
                for rec in by_import.get(mod, ()):
                    key = (rec["module"], rec["declaration"], rec["kind"])
                    if key not in seen_in_env:
                        seen_in_env.add(key)
                        emitted.append(json.dumps(rec, ensure_ascii=False))
            payload = "\n".join(emitted) + ("\n" if emitted else "")
            handle_match = re.search(r"IO\.FS\.Handle\.mk\s+(\".*?\")\s+\.write", driver_text)
            if handle_match:
                Path(json.loads(handle_match.group(1))).write_text(payload, encoding="utf-8")
                return subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")
            return subprocess.CompletedProcess(cmd, 0, stdout=payload, stderr="")

        regs = {"groups": [{"imports": list(by_import)}], "sources": []}
        with tempfile.TemporaryDirectory() as tmp:
            empty_root = Path(tmp)
            (empty_root / "CnLaw/Semantics").mkdir(parents=True)
            with patch.object(nv, "ROOT", empty_root), \
                    patch("verification.check_semantics_conformance.edition_owner_candidates", return_value=set()), \
                    patch("verification.check_semantics_conformance.organization_owner_candidates", return_value=set()), \
                    patch.object(nv.subprocess, "run", side_effect=fake_subprocess_run):
                out_mono = io.StringIO()
                with contextlib.redirect_stdout(out_mono):
                    mono = nv.discover_bindings(regs, batch_size=50)
                out_batched = io.StringIO()
                with contextlib.redirect_stdout(out_batched):
                    batched = nv.discover_bindings(regs, batch_size=1)
        self.assertEqual(batched, mono)
        self.assertEqual(out_batched.getvalue(), out_mono.getvalue())

    def test_article_cache_preserves_extraction_review_targets(self) -> None:
        from parsers import parse_single_markdown

        quote = "甲办理登记。"
        parsed = parse_single_markdown("fixture", Path("fixture.md"), "fixture.md",
                                       source_bytes=f"第一条 {quote}\n".encode())
        source = dict(law="fixture", edition="v1", sha256="a" * 64)
        binding = dict(module="Fixture", declaration="Fixture.rule", directModel=True,
                       registration="registered", law="fixture", edition="v1", article=1,
                       suffix=0, paragraph="1", quotation=quote, mappedText=[{"terms": ["登记"]}])
        record = dict(path="1", quote=quote, verified=False,
                      structured={"kind": "duty", "who": "甲", "what": "办理"})
        row = dict(key=["fixture", "v1", 1, 0], records=[record], verifiedModels=[])
        stdout = "ARTICLE RECORD RESULT " + json.dumps(row) + "\n"
        prefix = "REVIEW NORM EXTRACTION "

        with tempfile.TemporaryDirectory() as tmp, \
                patch.object(nv, "load_national_index", return_value=[]), \
                patch.object(nv, "conclusions_input_fingerprint", return_value="tree"), \
                patch.object(nv, "_verifier_core_digest", return_value="core"), \
                patch.object(nv, "compute_law_fingerprint", return_value=("fp", parsed)), \
                patch.object(nv, "render_article_coverage", return_value=("driver", [], 1)), \
                patch.object(nv.subprocess, "check_output", side_effect=["a" * 40, "b" * 40]), \
                patch.object(nv.subprocess, "run", return_value=subprocess.CompletedProcess(
                    [], 0, stdout=stdout)) as run:
            output = Path(tmp) / "report.json"

            def reviews():
                with contextlib.redirect_stdout(io.StringIO()) as log:
                    nv.report_article_coverage([binding], {}, {"snap": source}, None, output, approved={})
                return [json.loads(line.removeprefix(prefix))
                        for line in log.getvalue().splitlines() if line.startswith(prefix)]

            cold = reviews()
            warm = reviews()
            run.assert_called_once()
            self.assertEqual(len(cold), 1)
            self.assertEqual(cold[0]["sourceTerm"], "登记")
            self.assertEqual(cold[0]["reviewTarget"]["revision"], "a" * 40)
            cold[0]["reviewTarget"]["revision"] = "b" * 40
            self.assertEqual(warm, cold)

    def test_article_batching_and_per_law_incremental_cache_hit_invalidation_and_no_cache(self) -> None:
        keys = [
            ("cn_01_001", "2018-03-11", i, 0) for i in range(1, 5)
        ] + [
            ("cn_03_001", "2020-05-28", i, 0) for i in range(1, 4)
        ] + [
            ("cn_04_026", "2021-01-22", 1, 0)
        ] + [
            ("cn_06_027", "2021-08-20", 1, 0)
        ]
        batches = nv.partition_article_batches(keys, law_batch_size=2, article_batch_size=5)
        self.assertEqual(len(batches), 3)
        self.assertEqual([len(b) for b in batches], [4, 4, 1])

        # End-to-end cache hit, selective per-law invalidation, --no-cache, and sync_registry compatibility
        with tempfile.TemporaryDirectory() as tmp:
            out_file = Path(tmp) / "conclusions.json"
            mod_a = Path(tmp) / "CnLaw/Semantics/LawA.lean"
            mod_b = Path(tmp) / "CnLaw/Semantics/LawB.lean"
            mod_a.parent.mkdir(parents=True)
            mod_a.write_text("-- law A v1\n", encoding="utf-8")
            mod_b.write_text("-- law B v1\n", encoding="utf-8")

            sources = {
                "Snap.A": {
                    "declaration": "Snap.A",
                    "owner": "CnLaw.Generated.A.NormVerify",
                    "law": "cn_01_001",
                    "edition": "2018-03-11",
                    "effective": "2018-03-11",
                    "sha256": "a" * 64,
                    "items": "Nat.N.A.items",
                    "statute": "Nat.S.A.statute",
                    "fingerprint": "Nat.S.A.sha256",
                },
                "Snap.B": {
                    "declaration": "Snap.B",
                    "owner": "CnLaw.Generated.B.NormVerify",
                    "law": "cn_04_026",
                    "edition": "2021-01-22",
                    "effective": "2021-07-15",
                    "sha256": "b" * 64,
                    "items": "Nat.N.B.items",
                    "statute": "Nat.S.B.statute",
                    "fingerprint": "Nat.S.B.sha256",
                },
            }
            bindings = [
                {
                    "declaration": "LawA.rule1",
                    "module": "CnLaw.Semantics.LawA",
                    "directModel": True,
                    "registration": "registered",
                    "law": "cn_01_001",
                    "edition": "2018-03-11",
                    "article": 1,
                    "suffix": 0,
                    "paragraph": "1",
                    "quotation": "甲。",
                    "mappedText": [{"terms": ["甲"]}],
                },
                {
                    "declaration": "LawB.rule1",
                    "module": "CnLaw.Semantics.LawB",
                    "directModel": True,
                    "registration": "registered",
                    "law": "cn_04_026",
                    "edition": "2021-01-22",
                    "article": 1,
                    "suffix": 0,
                    "paragraph": "1",
                    "quotation": "乙。",
                    "mappedText": [{"terms": ["乙"]}],
                },
            ]
            catalog = [
                {"law_id": "cn_01_001", "sha256": "a" * 64, "module": "Nat.S.A", "effective_date": "2018-03-11"},
                {"law_id": "cn_04_026", "sha256": "b" * 64, "module": "Nat.S.B", "effective_date": "2021-07-15"},
            ]
            lean_eval_drivers: list[str] = []

            def fake_run(cmd, **kwargs):
                if cmd[:2] == ["lake", "build"]:
                    return subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")
                driver = Path(cmd[-1]).read_text(encoding="utf-8")
                lean_eval_drivers.append(driver)
                lines = []
                if "LawA.rule1" in driver:
                    lines.append("ARTICLE RECORD RESULT " + json.dumps({
                        "key": ["cn_01_001", "2018-03-11", 1, 0],
                        "records": [{"path": "1", "quote": "甲。", "verified": True, "structured": None}],
                        "verifiedModels": [["LawA.rule1", True]],
                        "verifiedIntroductions": [],
                    }, ensure_ascii=False))
                if "LawB.rule1" in driver:
                    lines.append("ARTICLE RECORD RESULT " + json.dumps({
                        "key": ["cn_04_026", "2021-01-22", 1, 0],
                        "records": [{"path": "1", "quote": "乙。", "verified": True, "structured": None}],
                        "verifiedModels": [["LawB.rule1", True]],
                        "verifiedIntroductions": [],
                    }, ensure_ascii=False))
                return subprocess.CompletedProcess(cmd, 0, stdout="\n".join(lines) + "\n", stderr="")

            from parsers import parse_single_markdown
            parsed_a = parse_single_markdown("cn_01_001", Path("a.md"), "a.md", source_bytes="第一条 甲。\n".encode("utf-8"))
            parsed_b = parse_single_markdown("cn_04_026", Path("b.md"), "b.md", source_bytes="第一条 乙。\n".encode("utf-8"))

            with patch.object(nv, "ROOT", Path(tmp)), \
                    patch.object(nv, "load_national_index", return_value=catalog), \
                    patch.object(nv, "conclusions_input_fingerprint", return_value="fp-tree"), \
                    patch.object(nv, "_verifier_core_digest", return_value="core-v1"), \
                    patch.object(nv, "_complete_source_articles", side_effect=lambda s, *a, **kw: parsed_a if s["law"] == "cn_01_001" else parsed_b), \
                    patch("semantic_coverage._live_articles", return_value={"1", "body"}), \
                    patch.object(nv.subprocess, "check_output", return_value="deadbeef\n"), \
                    patch.object(nv.subprocess, "run", side_effect=fake_run):

                # 1. Cold run with law_batch_size=1 runs 2 separate Lean drivers and writes lawFingerprints
                with contextlib.redirect_stdout(io.StringIO()):
                    nv.report_article_coverage(
                        bindings, {}, sources, None, out_file, approved={}, law_batch_size=1
                    )
                self.assertEqual(len(lean_eval_drivers), 2)
                report1 = json.loads(out_file.read_text(encoding="utf-8"))
                self.assertEqual(report1["summary"], {"covered": 2, "total": 2, "observedConclusions": 2})
                self.assertEqual(set(report1["lawFingerprints"]), {"cn_01_001@2018-03-11", "cn_04_026@2021-01-22"})

                # Verify sync_registry compatibility with additive lawFingerprints field
                reports_dir = Path(tmp) / "reports"
                reports_dir.mkdir()
                (reports_dir / "norm_verify_article_conclusions.json").write_text(
                    out_file.read_text(encoding="utf-8"), encoding="utf-8"
                )
                snap = sync_registry.read_normverify_article_snapshot(Path(tmp))
                self.assertEqual(snap["covered"], 2)

                # 2. Warm run with zero changes runs 0 Lean drivers!
                lean_eval_drivers.clear()
                with contextlib.redirect_stdout(io.StringIO()):
                    nv.report_article_coverage(
                        bindings, {}, sources, None, out_file, approved={}, law_batch_size=1
                    )
                self.assertEqual(len(lean_eval_drivers), 0)
                self.assertEqual(json.loads(out_file.read_text(encoding="utf-8")), report1)

                # 3. Editing ONLY LawB.lean invalidates ONLY cn_04_026 (1 Lean driver, cn_01_001 reused from cache!)
                mod_b.write_text("-- law B v2 edited\n", encoding="utf-8")
                lean_eval_drivers.clear()
                with contextlib.redirect_stdout(io.StringIO()):
                    nv.report_article_coverage(
                        bindings, {}, sources, None, out_file, approved={}, law_batch_size=1
                    )
                self.assertEqual(len(lean_eval_drivers), 1)
                self.assertIn("LawB.rule1", lean_eval_drivers[0])
                self.assertNotIn("LawA.rule1", lean_eval_drivers[0])

                # 4. use_cache=False (--no-cache) forces cold re-evaluation of all laws
                lean_eval_drivers.clear()
                with contextlib.redirect_stdout(io.StringIO()):
                    nv.report_article_coverage(
                        bindings, {}, sources, None, out_file, approved={}, law_batch_size=1, use_cache=False
                    )
                self.assertEqual(len(lean_eval_drivers), 2)

    def test_sharded_corpus_national_per_article_dir_manifest_and_lexer_decoys(self) -> None:
        from corpus_checksums import article_directory_digest
        import statute_catalog

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            nat_dir = root / "corpus/national/cn_99_001/articles"
            nat_dir.mkdir(parents=True)
            readme = "# 测试单行法\n\n(the last from 2022-05-01)\n".encode("utf-8")
            art1 = "第一条 国家保护公民合法权益。\n".encode("utf-8")
            art2 = "第二条 本法自公布之日起施行。\n".encode("utf-8")
            (nat_dir / "README.md").write_bytes(readme)
            (nat_dir / "第一条.md").write_bytes(art1)
            (nat_dir / "第二条.md").write_bytes(art2)
            pins = {
                "README.md": hashlib.sha256(readme).hexdigest(),
                "第一条.md": hashlib.sha256(art1).hexdigest(),
                "第二条.md": hashlib.sha256(art2).hexdigest(),
            }
            inst = statute_catalog.read_instrument(root, nat_dir, [p for p in nat_dir.iterdir() if p.is_file()])
            body_sha = inst["sha256"]
            row = {
                "law_id": "cn_99_001",
                "edition": "2022-04-01",
                "kind": "consolidated_edition",
                "format": "per_article_dir",
                "file": "articles",
                "sha256": article_directory_digest(pins),
                "files_sha256": pins,
                "body_sha256": body_sha,
            }
            manifest_path = root / "corpus/national/cn_99_001/source.json"
            source = {
                "law": "cn_99_001",
                "edition": "2022-04-01",
                "effective": "2022-05-01",
                "sha256": body_sha,
                "complete_text": {
                    "manifest": "corpus/national/cn_99_001/source.json",
                    "file": "articles",
                },
            }
            # Both {"sources": [row]} and [row] manifest envelopes must succeed
            for envelope in ({"sources": [row]}, [row]):
                manifest_path.write_text(json.dumps(envelope, ensure_ascii=False), encoding="utf-8")
                parsed = nv._complete_source_articles_inline(source, root)
                self.assertEqual(len(parsed), 2)

            # Exercise a non-canonical parent on hosts without symlink privileges too.
            alternate = root / "corpus" / ".."
            self.assertEqual(nv._complete_source_articles_inline(source, alternate), parsed)
            self.assertEqual(parsed[0].source_file, "corpus/national/cn_99_001/articles/第一条.md")

            # Wrong body_sha256 fails closed
            bad_source = {**source, "sha256": "0" * 64}
            with self.assertRaisesRegex(ValueError, "digest mismatch"):
                nv._complete_source_articles_inline(bad_source, root)

            # Tampered article file fails closed
            (nat_dir / "第一条.md").write_bytes("第一条 篡改。\n".encode("utf-8"))
            with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
                nv._complete_source_articles_inline(source, root)
            with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
                nv._complete_source_articles_inline(source, alternate)

        # Nested block comment containing unpaired `"` and `-- -/` must not swallow real declarations (#41 item 2)
        tricky = (
            '/- outer /- inner unpaired " quote and -- line marker -/ still comment " -/\n'
            'def real := Provision.mk (.registered "cn_04_026") "2021-01-22" (.ordinary 1) "1"\n'
        )
        self.assertEqual(
            nv._scan_text_for_laws(tricky, {"cn_04_026": {"cn_04_026"}}, check_dynamic=True),
            {"cn_04_026"},
        )
        tricky_dyn = tricky + "def bad (x : String) := LawIdentity.registered x\n"
        self.assertIsNone(nv._scan_text_for_laws(tricky_dyn, {"cn_04_026": {"cn_04_026"}}, check_dynamic=True))

        # Narrowed conclusions_input_fingerprint watches NormVerify inputs without whole-scripts bloat
        self.assertEqual(nv.REQUIRED_REGRESSIONS_REL, "data/norm_verify_required_regressions.json")
        self.assertIn("corpus", nv.NORMVERIFY_FINGERPRINT_PATHS)
        self.assertIn("scripts/norm_verify_witnesses.lean", nv.NORMVERIFY_FINGERPRINT_PATHS)
        self.assertIn(nv.REQUIRED_REGRESSIONS_REL, nv.NORMVERIFY_FINGERPRINT_PATHS)
        self.assertIn(nv.REQUIRED_REGRESSIONS_REL, nv.GLOBAL_VERIFIER_EXACT_PATHS)
        self.assertNotIn("scripts/tests/fixtures/norm_verify_required_regressions.json", nv.NORMVERIFY_FINGERPRINT_PATHS)
        self.assertNotIn("scripts/tests/fixtures/norm_verify_required_regressions.json", nv.GLOBAL_VERIFIER_EXACT_PATHS)
        self.assertIn("scripts/norm_verify_registrations", nv.NORMVERIFY_FINGERPRINT_PATHS)
        self.assertNotIn("scripts", nv.NORMVERIFY_FINGERPRINT_PATHS)

    def test_newly_activated_complete_text_transition_protects_22_in_flight_prs_and_fails_closed(self) -> None:
        from datetime import date

        # Single source of truth: complete_text_transition.json owns expires_on, grandfathered_prs, and negative controls.
        self.assertFalse(hasattr(nv, "COMPLETE_TEXT_TRANSITION_EXPIRES"))
        self.assertFalse(hasattr(nv, "COMPLETE_TEXT_TRANSITION_PRS"))
        self.assertFalse(hasattr(nv, "COMPLETE_TEXT_TRANSITION_EXCLUDED_CONTROLS"))

        expected_ready = {
            2663, 2646, 2577, 2571, 2490, 2354, 2331, 2240,
            2239, 2237, 2198, 2196, 2145, 2142, 1694,
        }
        expected_draft = {2671, 2616, 2575, 2573, 2561, 2372, 2254}
        manifest = nv.COMPLETE_TEXT_TRANSITION_MANIFEST
        raw_manifest = json.loads(manifest.read_text(encoding="utf-8"))
        for required_key in (
            "purpose",
            "snapshot_at",
            "expires_on",
            "excluded_negative_controls",
            "grandfathered_prs",
            "semantics_paths",
        ):
            self.assertIn(required_key, raw_manifest)
        self.assertTrue(isinstance(raw_manifest["purpose"], str) and raw_manifest["purpose"].strip())

        cfg = nv.load_complete_text_transition_config()
        assert cfg is not None
        self.assertEqual(cfg["expires_on"], "2026-12-28")
        self.assertEqual(cfg["excluded_negative_controls"], frozenset({1856, 2074, 2348}))
        self.assertEqual(cfg["grandfathered_prs"], expected_ready | expected_draft)
        self.assertFalse(cfg["grandfathered_prs"] & cfg["excluded_negative_controls"])
        self.assertNotIn("cn_01_001", nv.COMPLETE_TEXT_TRANSITION_LAWS)
        self.assertEqual(len(nv.COMPLETE_TEXT_TRANSITION_LAWS), 13)

        frozen = raw_manifest["semantics_paths"]
        self.assertEqual(set(frozen), {str(n) for n in cfg["grandfathered_prs"]})
        sem = {"CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean"}
        self.assertEqual(set(frozen["2663"]), sem)
        for pr_num in sorted(cfg["grandfathered_prs"]):
            paths = set(frozen[str(pr_num)]) | {"scripts/tests/test_demo.py"}
            self.assertEqual(
                nv.newly_activated_complete_text_transition(pr_num, paths, today=date(2026, 12, 28)),
                (True, "2026-12-28"),
            )

        # Auto-expires the day after 2026-12-28
        self.assertEqual(
            nv.newly_activated_complete_text_transition(2663, sem, today=date(2026, 12, 29)),
            (False, None),
        )

        # Single-source-of-truth proof: editing expires_on in manifest directly governs the transition cutoff
        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            custom_manifest = tmp_dir / "custom_transition.json"
            custom_payload = {**raw_manifest, "expires_on": "2026-12-24"}
            custom_manifest.write_text(json.dumps(custom_payload, ensure_ascii=False), encoding="utf-8")
            self.assertEqual(
                nv.newly_activated_complete_text_transition(
                    2663, sem, today=date(2026, 12, 24), manifest_path=custom_manifest
                ),
                (True, "2026-12-24"),
            )
            self.assertEqual(
                nv.newly_activated_complete_text_transition(
                    2663, sem, today=date(2026, 12, 25), manifest_path=custom_manifest
                ),
                (False, None),
            )
            # Missing manifest restores full strictness (False, None)
            self.assertEqual(
                nv.newly_activated_complete_text_transition(
                    2663, sem, today=date(2026, 12, 20), manifest_path=tmp_dir / "absent.json"
                ),
                (False, None),
            )
            # Malformed manifest fields fail closed with ValueError
            for bad_patch in (
                {"expires_on": None},
                {"grandfathered_prs": [2663]},  # mismatches semantics_paths keys
                {"grandfathered_prs": [*raw_manifest["grandfathered_prs"], 1856]},  # overlaps negative control
            ):
                bad_file = tmp_dir / "bad_transition.json"
                bad_file.write_text(json.dumps({**raw_manifest, **bad_patch}, ensure_ascii=False), encoding="utf-8")
                with self.assertRaises(ValueError):
                    nv.newly_activated_complete_text_transition(
                        2663, sem, today=date(2026, 12, 20), manifest_path=bad_file
                    )

        # Negative controls, unlisted PRs, non-Semantics PRs, and guarded-infra self-edits fail closed
        for pr_num, paths in (
            (None, sem),
            (1856, sem),
            (2074, sem),
            (2348, sem),
            (9999, sem),
            (2663, {"README.md"}),
            (2663, sem | {"CnLaw/Semantics/Unrelated.lean"}),
            (2663, sem | {"scripts/parsers.py"}),
            (2663, sem | {"scripts/verification/complete_text_transition.json"}),
            (2663, sem | {"scripts/generation/build_norm_verify.py"}),
            (2663, sem | {"CnLaw/Kernel/LegalModel.lean"}),
            (2663, sem | {".github/workflows/ci.yml"}),
        ):
            self.assertEqual(
                nv.newly_activated_complete_text_transition(pr_num, paths, today=date(2026, 12, 20)),
                (False, None),
            )

    def test_six_previously_unbound_sources_carry_complete_text_and_resolve_units(self) -> None:
        root = Path(__file__).resolve().parents[2]
        raw_regs = nv.load_registrations(root=root)
        with_snap = nv.with_validity_snapshots(raw_regs)
        sources = nv.registered_sources(with_snap)

        expected = {
            'cn_02_001': ('2022-03-11', [73, 81, 88]),
            'cn_02_002': ('2020-10-17', [54, 55]),
            'cn_02_016': ('2025-10-28', [3, 24, 42]),
            'cn_02_033': ('2025-10-28', [9, 25, 40]),
            'cn_02_055': ('2026-03-12', [1, 33, 65]),
            'cn_09_009': ('2010-08-28', [7, 14, 24]),
        }
        for law, (edition, sample_articles) in expected.items():
            with self.subTest(law=law):
                matching = [s for s in sources.values() if s['law'] == law and s['edition'] == edition]
                self.assertEqual(len(matching), 1, f'{law} {edition} must have exactly one snapshot source')
                src = matching[0]
                self.assertEqual(
                    src.get('complete_text'),
                    {'manifest': f'corpus/national/{law}/source.json', 'file': 'articles'},
                )
                parsed = nv._complete_source_articles(src, root=root)
                for art in sample_articles:
                    units = nv.independently_pinned_units(src, art, 0, parsed)
                    self.assertIn('0', units)
                    self.assertTrue(units['0'].strip())

        decl55 = 'CnLawNormVerify.TemporalValidity.snapshot_cn_02_055_2026_03_12'
        self.assertIn(decl55, sources)
        self.assertEqual(sources[decl55]['complete_text']['manifest'], 'corpus/national/cn_02_055/source.json')

    def test_directory_marker_cleanup_preserves_dotted_article_order(self) -> None:
        import parsers

        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            for label in ("第91.3条", "第91条之三", "第91.03条", "第91条"):
                (directory / f"{label}.md").write_text(f"# {label}\n正文。（完）\n", encoding="utf-8")
            self.assertEqual(
                [path.stem for path in parsers.china_law_article_paths(directory)],
                ["第91条", "第91.03条", "第91.3条", "第91条之三"],
            )
            articles = parsers.parse_china_law_dir("test", directory)

        self.assertEqual(
            [art.article_no for art in articles],
            [91, parsers.ArticleId(91, dot="03"), parsers.ArticleId(91, dot="3"), parsers.ArticleId(91, 3)],
        )
        self.assertEqual([art.full_text for art in articles], ["正文。（完）"] * 3 + ["正文。"])

    def test_repeated_editorial_markers_are_preserved(self) -> None:
        import parsers

        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            (directory / "第1条.md").write_text("# 第1条\n正文。（完）（完）\n", encoding="utf-8")
            articles = parsers.parse_china_law_dir("test", directory)
            self.assertEqual(articles[0].full_text, "正文。（完）（完）")
            parsers.strip_trailing_editorial_end_marker(articles)
            self.assertEqual(articles[0].full_text, "正文。（完）（完）")

    def test_trailing_editorial_end_marker_parser_pure_unit(self) -> None:
        """Pure zero-I/O check for trailing `（完）` stripping on final article vs lawful `完` prose."""
        import parsers

        non_final = parsers.Article(
            law_id="cn_02_041",
            article_no=1,
            header_raw="第一条",
            paragraphs=[
                parsers.Paragraph(
                    para_no=1,
                    text="应当在三十日内完成，执行完毕后保持完整。（完）",
                    line_no=3,
                )
            ],
            open_texture=[],
            source_file="corpus/national/cn_02_041/articles/第001条.md",
            line_no=1,
        )
        final_with_marker = parsers.Article(
            law_id="cn_02_041",
            article_no=21,
            header_raw="第二十一条",
            paragraphs=[
                parsers.Paragraph(
                    para_no=1,
                    text="本法自2016年1月1日起施行。（完）",
                    line_no=3,
                )
            ],
            open_texture=[],
            source_file="corpus/national/cn_02_041/articles/第021条.md",
            line_no=1,
        )
        parsers.strip_trailing_editorial_end_marker([non_final, final_with_marker])
        self.assertEqual(non_final.full_text, "应当在三十日内完成，执行完毕后保持完整。（完）")
        self.assertEqual(final_with_marker.full_text, "本法自2016年1月1日起施行。")
        self.assertEqual(final_with_marker.paragraphs[0].text, "本法自2016年1月1日起施行。")

        no_punct = parsers.Article(
            law_id="cn_02_041",
            article_no=21,
            header_raw="第二十一条",
            paragraphs=[parsers.Paragraph(para_no=1, text="详见附件（完）", line_no=3)],
            open_texture=[],
            source_file="corpus/national/cn_02_041/articles/第021条.md",
            line_no=1,
        )
        parsers.strip_trailing_editorial_end_marker([no_punct])
        self.assertEqual(no_punct.full_text, "详见附件（完）")

    def test_parse_china_law_dir_verified_bytes_fails_closed_on_snapshot_drift(self) -> None:
        """`verified_bytes` must never silently read unpinned files or accept missing/extra keys."""
        import corpus_checksums
        import normverify_fast as nf
        import os
        import parsers
        import statute_catalog

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            nat_dir = root / "corpus/national/cn_99_001/articles"
            nat_dir.mkdir(parents=True)
            readme = "# 测试单行法\n\n(the last from 2022-05-01)\n".encode("utf-8")
            art1 = "第一条 国家保护公民合法权益。\n".encode("utf-8")
            art2 = "第二条 本法自公布之日起施行。\n".encode("utf-8")
            art3 = "第三条 未固定增补条文。\n".encode("utf-8")
            (nat_dir / "README.md").write_bytes(readme)
            (nat_dir / "第一条.md").write_bytes(art1)
            (nat_dir / "第二条.md").write_bytes(art2)
            pins = {
                "README.md": hashlib.sha256(readme).hexdigest(),
                "第一条.md": hashlib.sha256(art1).hexdigest(),
                "第二条.md": hashlib.sha256(art2).hexdigest(),
            }
            body_sha = statute_catalog.instrument_body_digest(
                [(name, pins[name]) for name in sorted(pins) if name not in ("README.md", "目录.md")]
            )
            dir_sha = corpus_checksums.article_directory_digest(pins)
            row = {
                "law_id": "cn_99_001",
                "edition": "2022-04-01",
                "kind": "consolidated_edition",
                "format": "per_article_dir",
                "file": "articles",
                "sha256": dir_sha,
                "files_sha256": pins,
                "body_sha256": body_sha,
            }
            manifest_path = root / "corpus/national/cn_99_001/source.json"
            manifest_path.write_text(json.dumps({"sources": [row]}, ensure_ascii=False), encoding="utf-8")
            source_file_mode = {
                "law": "cn_99_001",
                "edition": "2022-04-01",
                "effective": "2022-05-01",
                "sha256": body_sha,
                "complete_text": {
                    "manifest": "corpus/national/cn_99_001/source.json",
                    "file": "articles",
                },
            }

            # Also wire up Mode 2 (`corpus_id` in corpus/manifest.json + national skeleton index)
            (root / "reports").mkdir(parents=True)
            (root / "CnLawNational/S/Constitutional").mkdir(parents=True)
            (root / "CnLawNational/S/Constitutional/S999.lean").write_text(
                "def a1 : Unit := ()\n", encoding="utf-8"
            )
            (root / "reports/national_300_skeleton_index.json").write_text(
                json.dumps(
                    {
                        "statutes": [
                            {
                                "law_id": "cn_99_001",
                                "module": "CnLawNational.S.Constitutional.S999",
                                "department_en": "Constitutional",
                                "serial": 999,
                                "title_zh": "中华人民共和国测试单行法",
                                "mirror_path": "法律/测试单行法",
                                "sha256": body_sha,
                                "effective_date": "2022-05-01",
                                "article_count": 2,
                                "paragraph_count": 2,
                                "is_unnumbered_body": False,
                            }
                        ]
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            (root / "corpus/manifest.json").write_text(
                json.dumps(
                    {
                        "corpora": [
                            {
                                "id": "demo_per_article",
                                "title_zh": "中华人民共和国测试单行法",
                                "norm_level": "nationalLaw",
                                "enacted_date": "2022-04-01",
                                "effective_date": "2022-05-01",
                                "local_file": "corpus/national/cn_99_001/articles",
                                "format": "per_article_dir",
                                "sha256": dir_sha,
                                "files_sha256": pins,
                            }
                        ]
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            source_corpus_mode = {
                "law": "cn_99_001",
                "edition": "2022-04-01",
                "effective": "2022-05-01",
                "sha256": body_sha,
                "complete_text": {
                    "manifest": "corpus/manifest.json",
                    "corpus_id": "demo_per_article",
                },
            }

            # Baseline succeeds cleanly across inline, registration, and fast loaders
            with patch("semantic_coverage._live_articles", return_value={"1", "2"}):
                baseline_inline = nv._complete_source_articles_inline(source_file_mode, root)
                baseline_reg = nv._complete_source_articles(source_file_mode, root=root)
                baseline_corpus = nv._complete_source_articles_inline(source_corpus_mode, root)
                baseline_fast = nf.verified_complete_articles(
                    source_file_mode, root=root, national_by_id={}, allow_manifest_autodiscover=False
                )
            for parsed in (baseline_inline, baseline_reg, baseline_corpus, baseline_fast):
                self.assertEqual([a.article_no for a in parsed], [1, 2])
                self.assertEqual(parsed[0].full_text, "国家保护公民合法权益。")

            # 1) Unpinned article file added BEFORE verification -> rejected by digest check
            injected = nat_dir / "第三条.md"
            injected.write_bytes(art3)
            with patch("semantic_coverage._live_articles", return_value={"1", "2"}):
                with self.assertRaisesRegex(ValueError, "Unexpected corpus file"):
                    nv._complete_source_articles_inline(source_file_mode, root)
                with self.assertRaisesRegex(ValueError, "Unexpected corpus file"):
                    nv._complete_source_articles(source_file_mode, root=root)
                with self.assertRaisesRegex(ValueError, "Unexpected corpus file"):
                    nv._complete_source_articles_inline(source_corpus_mode, root)
            injected.unlink()

            # 2) Unpinned article file injected AFTER digest verification and BEFORE parsing
            #    (deterministic monkeypatch hook, zero sleep/race) -> MUST fail closed and never read_text!
            orig_read_verified = corpus_checksums.read_verified_corpus
            orig_read_text = Path.read_text

            def read_text_guard(path_self: Path, *args, **kwargs):
                if path_self.resolve() == injected.resolve():
                    raise AssertionError("unpinned article file must never be read when verified_bytes is supplied")
                return orig_read_text(path_self, *args, **kwargs)

            def inject_after_verify(r: Path, entry: dict) -> dict[str, bytes]:
                verified = orig_read_verified(r, entry)
                injected.write_bytes(art3)
                return verified

            for label, fn in (
                ("inline_file", lambda: nv._complete_source_articles_inline(source_file_mode, root)),
                ("registrations_file", lambda: nv._complete_source_articles(source_file_mode, root=root)),
                ("inline_corpus_id", lambda: nv._complete_source_articles_inline(source_corpus_mode, root)),
                ("registrations_corpus_id", lambda: nv._complete_source_articles(source_corpus_mode, root=root)),
                (
                    "fast_file",
                    lambda: nf.verified_complete_articles(
                        source_file_mode, root=root, national_by_id={}, allow_manifest_autodiscover=False
                    ),
                ),
            ):
                with self.subTest(loader=label):
                    if injected.exists():
                        injected.unlink()
                    with (
                        patch("semantic_coverage._live_articles", return_value={"1", "2"}),
                        patch.object(corpus_checksums, "read_verified_corpus", side_effect=inject_after_verify),
                        patch.object(Path, "read_text", autospec=True, side_effect=read_text_guard),
                    ):
                        with self.assertRaisesRegex(ValueError, r"Verified article snapshot mismatch.*unverified"):
                            fn()
                    self.assertTrue(injected.is_file())
                    injected.unlink()

            # 3) Missing pinned file after verification, extra verified_bytes key, wrong rel_root, and symlink -> fail closed
            verified_snapshot = orig_read_verified(
                root,
                {
                    "local_file": "corpus/national/cn_99_001/articles",
                    "format": "per_article_dir",
                    "sha256": dir_sha,
                    "files_sha256": pins,
                },
            )
            with self.assertRaisesRegex(ValueError, r"Verified article snapshot mismatch.*missing"):
                parsers.parse_china_law_dir(
                    "cn_99_001",
                    nat_dir,
                    root,
                    verified_bytes={**verified_snapshot, "corpus/national/cn_99_001/articles/第三条.md": art3},
                )
            with self.assertRaisesRegex(ValueError, "not relative to rel_root"):
                parsers.parse_china_law_dir("cn_99_001", nat_dir, root / "reports", verified_bytes=verified_snapshot)

            def delete_art2_after_verify(r: Path, entry: dict) -> dict[str, bytes]:
                verified = orig_read_verified(r, entry)
                (nat_dir / "第二条.md").unlink()
                return verified

            with patch.object(corpus_checksums, "read_verified_corpus", side_effect=delete_art2_after_verify):
                with self.assertRaisesRegex(ValueError, r"Verified article snapshot mismatch.*missing"):
                    nv._complete_source_articles_inline(source_file_mode, root)
            (nat_dir / "第二条.md").write_bytes(art2)

            try:
                os.symlink(nat_dir / "第一条.md", injected)
                symlink_created = True
            except OSError:
                symlink_created = False
            if symlink_created:
                try:
                    with self.assertRaisesRegex(ValueError, "Symlinked article file"):
                        parsers.parse_china_law_dir("cn_99_001", nat_dir, root, verified_bytes=verified_snapshot)
                finally:
                    injected.unlink()

            # 4) Existing pinned file mutated on disk AFTER verification -> verified bytes are parsed, never disk tamper
            def tamper_art1_after_verify(r: Path, entry: dict) -> dict[str, bytes]:
                verified = orig_read_verified(r, entry)
                (nat_dir / "第一条.md").write_bytes("第一条 磁盘篡改正文。\n".encode("utf-8"))
                return verified

            with patch.object(corpus_checksums, "read_verified_corpus", side_effect=tamper_art1_after_verify):
                tamper_safe = nv._complete_source_articles_inline(source_file_mode, root)
            self.assertEqual(tamper_safe[0].full_text, "国家保护公民合法权益。")
            (nat_dir / "第一条.md").write_bytes(art1)

            # 5) Normal verified_bytes=None call preserves original behavior (reads all articles on disk)
            injected.write_bytes(art3)
            unpinned_direct = parsers.parse_china_law_dir("cn_99_001", nat_dir, root)
            self.assertEqual([a.article_no for a in unpinned_direct], [1, 2, 3])
            self.assertEqual(unpinned_direct[2].full_text, "未固定增补条文。")
            self.assertEqual(unpinned_direct[2].source_file, "corpus/national/cn_99_001/articles/第三条.md")

    def test_trailing_editorial_end_marker_stripped_consistently_across_conformance_and_coverage(self) -> None:
        """Verify trailing `（完）` on final article is stripped in parsing while keeping raw pins & lawful `完`."""
        import norm_verify_registrations as nvr
        import onboard_national_source as ons
        import statute_catalog
        from verification import check_semantics_conformance as csc

        art1_raw = "# 第一条\n\n工作应当按期完成，核对完毕后归档保存完整。\n".encode("utf-8")
        art21_with_marker = "# 第二十一条\n\n本法自2016年1月1日起施行。（完）\n".encode("utf-8")
        art21_clean = "# 第二十一条\n\n本法自2016年1月1日起施行。\n".encode("utf-8")

        def run_case(art21_bytes: bytes) -> tuple[list[str], dict[str, str], dict]:
            with tempfile.TemporaryDirectory() as tmp:
                tmp_root = Path(tmp) / "repo"
                pins = {
                    "第001条.md": hashlib.sha256(art1_raw).hexdigest(),
                    "第021条.md": hashlib.sha256(art21_bytes).hexdigest(),
                }
                body_sha = statute_catalog.instrument_body_digest(sorted(pins.items()))
                assert body_sha is not None

                s_dir = tmp_root / "CnLawNational/S/Constitutional"
                n_dir = tmp_root / "CnLawNational/N/Constitutional"
                s_dir.mkdir(parents=True)
                n_dir.mkdir(parents=True)
                (n_dir / "S041.lean").write_text("-- stub\n", encoding="utf-8")
                (s_dir / "S041.lean").write_text(
                    "\n".join([
                        "namespace CnLawNational.S.Constitutional.S041",
                        'def s_1 : Sec := ⟨"cn_02_041#art1", "cn_02_041", 1, .inForce, [("1", .inForce)], [], "法律/测试荣誉法/第001条.md", 1, 0, []⟩',
                        'def s_21 : Sec := ⟨"cn_02_041#art21", "cn_02_041", 21, .inForce, [("1", .inForce)], [], "法律/测试荣誉法/第021条.md", 1, 0, []⟩',
                        "end CnLawNational.S.Constitutional.S041",
                        "",
                    ]),
                    encoding="utf-8",
                )
                (tmp_root / "reports").mkdir(parents=True)
                (tmp_root / "reports/national_300_skeleton_index.json").write_bytes(
                    ons._json_bytes({
                        "pinned_mirror_commit": ons.COMMIT,
                        "totals": {"live_statutes": 1},
                        "statutes": [{
                            "law_id": "cn_02_041",
                            "module": "CnLawNational.S.Constitutional.S041",
                            "department": "宪法相关法",
                            "department_en": "Constitutional",
                            "serial": 41,
                            "title_zh": "中华人民共和国国家勋章和国家荣誉称号法",
                            "short_title": "国家勋章和国家荣誉称号法",
                            "mirror_path": "法律/测试荣誉法",
                            "sha256": body_sha,
                            "effective_date": "2016-01-01",
                            "article_count": 2,
                            "paragraph_count": 2,
                            "sharded_parts": 0,
                            "is_unnumbered_body": False,
                        }],
                    })
                )
                (tmp_root / "corpus/catalog").mkdir(parents=True)
                mirror_bytes = ons._json_bytes({
                    "commit": ons.COMMIT,
                    "instruments": [{
                        "path": "法律/测试荣誉法",
                        "title": "中华人民共和国国家勋章和国家荣誉称号法",
                        "effective": "2016-01-01",
                        "articles": 2,
                        "state": "text",
                        "sha256": body_sha,
                    }],
                })
                (tmp_root / "corpus/catalog/mirror_8cfb75c.json").write_bytes(mirror_bytes)
                (tmp_root / "corpus/catalog/sources.json").write_bytes(
                    ons._json_bytes({"sha256": {"mirror_8cfb75c.json": hashlib.sha256(mirror_bytes).hexdigest()}})
                )
                (tmp_root / "scripts").mkdir(parents=True)
                (tmp_root / "scripts/norm_verify_registrations.json").write_text(
                    '{"sources": [], "groups": []}\n',
                    encoding="utf-8",
                )

                in_dir = Path(tmp) / "input"
                in_dir.mkdir()
                (in_dir / "第001条.md").write_bytes(art1_raw)
                (in_dir / "第021条.md").write_bytes(art21_bytes)

                res = ons.onboard_statute("cn_02_041", root=tmp_root, input_path=in_dir, edition="2015-12-27")
                self.assertEqual(res["status"], "onboarded")
                # Raw pinned bytes and body_sha256 == statute_sha256 remain untouched!
                self.assertEqual(
                    (tmp_root / "corpus/national/cn_02_041/articles/第021条.md").read_bytes(),
                    art21_bytes,
                )
                manifest_row = json.loads(
                    (tmp_root / "corpus/national/cn_02_041/source.json").read_text(encoding="utf-8")
                )[0]
                self.assertEqual(manifest_row["body_sha256"], body_sha)
                self.assertEqual(manifest_row["statute_sha256"], body_sha)
                self.assertEqual(ons.verify_corpus_national_tree(tmp_root), 1)

                regs = nvr.load_registrations(
                    tmp_root / "scripts/norm_verify_registrations.json",
                    root=tmp_root,
                )
                src = regs["sources"][0]
                rows = csc.complete_source_rows(src, root=tmp_root)
                parsed_arts = nvr.complete_source_articles(src, root=tmp_root)
                units = nv.independently_pinned_units(src, 21, 0, parsed_articles=parsed_arts)
                conclusion = nv.full_article_conclusion(units, [], [], [])
                return rows, units, conclusion

        rows_marker, units_marker, conc_marker = run_case(art21_with_marker)
        rows_clean, units_clean, conc_clean = run_case(art21_clean)

        self.assertEqual(rows_marker, rows_clean)
        self.assertFalse(any("（完）" in r for r in rows_marker))
        self.assertTrue(any("完成" in r and "完毕" in r and "完整" in r for r in rows_marker))
        self.assertEqual(
            units_marker,
            {"0": "本法自2016年1月1日起施行。", "1": "本法自2016年1月1日起施行。"},
        )
        self.assertEqual(units_marker, units_clean)
        self.assertEqual(conc_marker["material"], 15)
        self.assertEqual(conc_clean["material"], 15)

    def test_required_regressions_manifest_under_data_invalidates_global_cache_and_digests(self) -> None:
        """Editing ONLY data/norm_verify_required_regressions.json must trigger global change,
        invalidate conclusions_fresh, and change _verifier_core_digest."""
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp) / "repo"
            tmp_root.mkdir()

            def git(*args: str) -> str:
                return subprocess.check_output(
                    [
                        "git",
                        "-c", "user.name=Test",
                        "-c", "user.email=test@example.invalid",
                        "-c", "commit.gpgsign=false",
                        *args,
                    ],
                    cwd=tmp_root,
                    text=True,
                ).strip()

            git("init", "-q")
            reg_rel = nv.REQUIRED_REGRESSIONS_REL
            self.assertEqual(reg_rel, "data/norm_verify_required_regressions.json")
            reg_file = tmp_root / reg_rel
            reg_file.parent.mkdir(parents=True, exist_ok=True)
            reg_file.write_text('{"regressions": ["demo.a"]}\n', encoding="utf-8", newline="\n")
            (tmp_root / "lean-toolchain").write_text("leanprover/lean4:v4.36.0\n", encoding="utf-8", newline="\n")
            git("add", "--", reg_rel, "lean-toolchain")
            git("commit", "-qm", "commit1")

            fp1 = nv.conclusions_input_fingerprint(root=tmp_root)
            core1 = nv._verifier_core_digest(tmp_root)
            report_path = tmp_root / "conclusions.json"
            report_path.write_text(
                json.dumps({"schema": 1, "selection": "discovered", "inputFingerprint": fp1}) + "\n",
                encoding="utf-8",
            )
            self.assertTrue(nv.conclusions_fresh(report_path, root=tmp_root))

            # Commit 2 changes ONLY data/norm_verify_required_regressions.json
            reg_file.write_text('{"regressions": ["demo.a", "demo.b"]}\n', encoding="utf-8", newline="\n")
            git("add", "--", reg_rel)
            git("commit", "-qm", "commit2")

            global_changed, changed_laws = nv.classify_verifier_changes([reg_rel], root=tmp_root)
            self.assertTrue(global_changed)
            self.assertEqual(changed_laws, set())

            fp2 = nv.conclusions_input_fingerprint(root=tmp_root)
            core2 = nv._verifier_core_digest(tmp_root)
            self.assertNotEqual(fp1, fp2)
            self.assertNotEqual(core1, core2)
            self.assertFalse(nv.conclusions_fresh(report_path, root=tmp_root))

    def test_dynamic_tactic_registered_and_public_import_fallback_both_entries(self) -> None:
        """Both incremental scanner (`_scan_text_for_laws`) and closure resolver (`_referenced_laws_in_closure`)
        must return None on equivalent dynamic `.registered` forms (including `by exact .registered s`),
        while keeping literal scoping, comment filtering, and `public import` traversal intact."""
        named_dyn = "def makeId (s : String) := LawIdentity.registered s\n"
        tactic_dyn = "def makeId (s : String) : LawIdentity := by exact .registered s\n"
        literal_tactic = '-- by exact .registered s\ndef makeId : LawIdentity := by exact .registered "cn_04_026"\n'
        domain_enum_only = "inductive Rank | registered (who : Nat)\ndef f := .registered 1\n"

        self.assertIsNone(nv._scan_text_for_laws(named_dyn, {}, check_dynamic=True))
        self.assertIsNone(nv._scan_text_for_laws(tactic_dyn, {}, check_dynamic=True))
        self.assertEqual(nv._scan_text_for_laws(literal_tactic, {}, check_dynamic=True), {"cn_04_026"})
        self.assertEqual(nv._scan_text_for_laws(domain_enum_only, {}, check_dynamic=True), set())

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / "CnLaw/Semantics/Topic").mkdir(parents=True)
            (tmp_root / "CnLaw/Semantics/Topic/Owner.lean").write_text(
                'def src := "cn_04_026"\n', encoding="utf-8"
            )
            (tmp_root / "CnLaw/Semantics/Topic/PublicConsumer.lean").write_text(
                "public import CnLaw.Semantics.Topic.Owner\ndef x := src\n", encoding="utf-8"
            )
            (tmp_root / "CnLaw/Semantics/Topic/DynNamed.lean").write_text(named_dyn, encoding="utf-8")
            (tmp_root / "CnLaw/Semantics/Topic/DynTactic.lean").write_text(tactic_dyn, encoding="utf-8")
            (tmp_root / "CnLaw/Semantics/Topic/LitTactic.lean").write_text(literal_tactic, encoding="utf-8")
            sources = {"cn_04_026": {"law": "cn_04_026"}}

            self.assertEqual(
                nv._semantics_import_closure({"CnLaw.Semantics.Topic.PublicConsumer"}, root=tmp_root),
                {"CnLaw.Semantics.Topic.PublicConsumer", "CnLaw.Semantics.Topic.Owner"},
            )
            self.assertEqual(
                nv._referenced_laws_in_closure({"CnLaw.Semantics.Topic.PublicConsumer"}, sources, root=tmp_root),
                {"cn_04_026"},
            )
            self.assertIsNone(
                nv._referenced_laws_in_closure({"CnLaw.Semantics.Topic.DynNamed"}, sources, root=tmp_root)
            )
            self.assertIsNone(
                nv._referenced_laws_in_closure({"CnLaw.Semantics.Topic.DynTactic"}, sources, root=tmp_root)
            )
            self.assertEqual(
                nv._referenced_laws_in_closure({"CnLaw.Semantics.Topic.LitTactic"}, sources, root=tmp_root),
                {"cn_04_026"},
            )

    def test_open_ctor_and_edition_ref_record_fallback_selects_all_leaves(self) -> None:
        """Opened LawIdentity constructor and explicit Edition.Reference record literal must return
        None in both base scanning and closure resolution, causing incremental leaf selection to
        include all generated leaves while literal `"cn_04_026"` stays scoped to its single leaf."""
        open_ctor_dyn = (
            "import CnLaw.Kernel.LawSource\n"
            "open CnLaw.LawSource\n"
            "open CnLaw.LawSource.LawIdentity (registered)\n"
            "def makeId (s : String) : LawIdentity := registered s\n"
        )
        ref_record_dyn = (
            "import CnLaw.Kernel.Edition\n"
            "def mkRef (s k : String) : CnLaw.Edition.Reference :=\n"
            "  { instrument := s, key := k }\n"
        )
        open_ctor_lit = (
            "import CnLaw.Kernel.LawSource\n"
            "open CnLaw.LawSource\n"
            "open CnLaw.LawSource.LawIdentity (registered)\n"
            'def okId : LawIdentity := registered "cn_04_026"\n'
        )
        ref_record_lit = (
            "import CnLaw.Kernel.Edition\n"
            "def okRef : CnLaw.Edition.Reference :=\n"
            '  { instrument := "cn_04_026", key := "2021-07-15" }\n'
        )
        local_instrument_enum = (
            "inductive InstKind | provincialLocalRegulation\n"
            "structure LocalDoc where instrument : InstKind\n"
            "def d : LocalDoc := { instrument := .provincialLocalRegulation }\n"
        )

        self.assertIsNone(nv._scan_text_for_laws(open_ctor_dyn, {}, check_dynamic=True))
        self.assertIsNone(nv._scan_text_for_laws(ref_record_dyn, {}, check_dynamic=True))
        self.assertEqual(nv._scan_text_for_laws(open_ctor_lit, {}, check_dynamic=True), {"cn_04_026"})
        self.assertEqual(nv._scan_text_for_laws(ref_record_lit, {}, check_dynamic=True), {"cn_04_026"})
        self.assertEqual(nv._scan_text_for_laws(local_instrument_enum, {}, check_dynamic=True), set())

        regs = {
            "sources": [
                {
                    "declaration": "NormSemanticsPilot.snapshot_cn_04_026",
                    "owner": "CnLaw.Generated.Administrative.S026.NormVerify",
                    "law": "cn_04_026",
                    "edition": "2021-01-22",
                    "effective": "2021-07-15",
                    "items": "CnLawNational.N.Administrative.S026.items",
                    "statute": "CnLawNational.S.Administrative.S026.statute",
                    "fingerprint": "CnLawNational.S.Administrative.S026.sha256",
                    "sha256": "a" * 64,
                },
                {
                    "declaration": "NormSemanticsPilot.snapshot_cn_05_002",
                    "owner": "CnLaw.Generated.Economic.S002.NormVerify",
                    "law": "cn_05_002",
                    "edition": "2018-08-31",
                    "effective": "2019-01-01",
                    "items": "CnLawNational.N.Economic.S002.items",
                    "statute": "CnLawNational.S.Economic.S002.statute",
                    "fingerprint": "CnLawNational.S.Economic.S002.sha256",
                    "sha256": "b" * 64,
                },
            ],
            "groups": [
                {
                    "module": "CnLaw.Generated.Administrative.S026.NormVerify",
                    "imports": [],
                    "checks": [],
                    "witnesses": [],
                    "sources": ["NormSemanticsPilot.snapshot_cn_04_026"],
                },
                {
                    "module": "CnLaw.Generated.Economic.S002.NormVerify",
                    "imports": [],
                    "checks": [],
                    "witnesses": [],
                    "sources": ["NormSemanticsPilot.snapshot_cn_05_002"],
                },
            ],
        }
        all_leaves = [
            "CnLaw.Generated.Administrative.S026.NormVerify",
            "CnLaw.Generated.Economic.S002.NormVerify",
        ]

        for label, snippet, expected_leaves in (
            ("open_ctor_dyn", open_ctor_dyn, all_leaves),
            ("source_inferred", "import CnLaw.Kernel.LawSource\nopen CnLaw.LawSource\n"
             'def demo : SourceText := ⟨⟨(by constructor!; exact "cn_04_" ++ "026"), "v", 13, "2"⟩, "TEST"⟩\n',
             all_leaves),
            ("source_literal", "import CnLaw.Kernel.LawSource\nopen CnLaw.LawSource\n"
             'def demo : SourceText := ⟨⟨.registered "cn_04_026", "v", 13, "2"⟩, "TEST"⟩\n',
             ["CnLaw.Generated.Administrative.S026.NormVerify"]),
            ("alias_dynamic", "import CnLaw.Kernel.Edition\nabbrev Ref := CnLaw.Edition.Reference\n"
             'def demo (s : String) : Ref := ⟨s, "v"⟩\n', all_leaves),
            ("ref_record_dyn", ref_record_dyn, all_leaves),
            ("ref_branch", "import CnLaw.Kernel.Edition\n"
             "def ref (s k : String) (b : Bool) : CnLaw.Edition.Reference :=\n"
             '  if b then ⟨"cn_04_026", k⟩ else ⟨s, k⟩\n', all_leaves),
            ("ref_nested_tactic", "import CnLaw.Kernel.Edition\n"
             "def ref (s : String) : CnLaw.Edition.Reference := let t := s; by constructor <;> exact t\n",
             all_leaves),
            ("ref_open_layout", "import CnLaw.Kernel.Edition\nopen /- split\n -/ CnLaw.Edition\n"
             "def ref (s : String) : Option Reference := some (by constructor <;> exact s)\n",
             all_leaves),
            ("ref_literal_wrap", "import CnLaw.Kernel.Edition\n"
             'def ref (k : String) : CnLaw.Edition.Reference := let t := k; ⟨"cn_04_026", t⟩\n',
             ["CnLaw.Generated.Administrative.S026.NormVerify"]),
            ("ref_pun", "import CnLaw.Kernel.Edition\n"
             "def mkRef (instrument key : String) : CnLaw.Edition.Reference := { instrument, key }\n", all_leaves),
            ("ref_concat_layout", "import CnLaw.Kernel.Edition\n"
             'def mkRef (s k : String) : CnLaw.Edition.Reference :=\n'
             '  { instrument := "cn_04_"\n       ++ s\n    key := k }\n', all_leaves),
            ("open_ctor_lit", open_ctor_lit, ["CnLaw.Generated.Administrative.S026.NormVerify"]),
            ("ref_record_lit", ref_record_lit, ["CnLaw.Generated.Administrative.S026.NormVerify"]),
        ):
            with self.subTest(case=label), tempfile.TemporaryDirectory() as tmp:
                tmp_root = Path(tmp)
                (tmp_root / "CnLaw/Generated/Administrative/S026").mkdir(parents=True)
                (tmp_root / "CnLaw/Generated/Economic/S002").mkdir(parents=True)
                (tmp_root / "CnLaw/Semantics/Topic").mkdir(parents=True)
                for leaf_rel in (
                    "CnLaw/Generated/Administrative/S026/NormVerify.lean",
                    "CnLaw/Generated/Economic/S002/NormVerify.lean",
                ):
                    (tmp_root / leaf_rel).write_text("\n".join(nv.HEADER) + "\n", encoding="utf-8", newline="\n")
                (tmp_root / "CnLaw/Semantics/Topic/Seed.lean").write_text("-- seed\n", encoding="utf-8", newline="\n")

                def git(*args: str) -> str:
                    return subprocess.check_output(["git", *args], cwd=tmp_root, text=True, encoding="utf-8").strip()

                git("init", "-q")
                git("config", "user.name", "Test")
                git("config", "user.email", "test@example.com")
                git("add", "--", "CnLaw")
                git("commit", "-qm", "base")
                base_sha = git("rev-parse", "HEAD")

                mod_path = tmp_root / "CnLaw/Semantics/Topic/NewModule.lean"
                mod_path.write_text(snippet, encoding="utf-8", newline="\n")
                git("add", "--", "CnLaw/Semantics/Topic/NewModule.lean")
                git("commit", "-qm", label)

                selected = nv.affected_generated_modules(regs, base_sha, root=tmp_root)
                self.assertEqual(selected, expected_leaves)


if __name__ == "__main__":
    unittest.main()
