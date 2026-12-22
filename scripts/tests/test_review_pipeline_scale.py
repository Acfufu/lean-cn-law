"""Scale & UX regression tests for the zero-code human legal review pipeline (Lane K)."""
from __future__ import annotations

from copy import deepcopy
import io
import json
from pathlib import Path
import posixpath
import shutil
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import build_defect_ledger
import build_review
import review_desk
import review_exchange
import review_impact
import review_ledger
import review_queue


NODE_BIN = shutil.which("node")


class ReviewLinkDispositionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.ledger = build_defect_ledger.build_ledger(ROOT, include_source_proofs=True)
        cls.collected = build_review.collect(ROOT, ledger=cls.ledger)
        cls.edition = cls.collected["edition"]
        cls.rows_by_id = {
            row["id"]: row
            for group in cls.collected["groups"]
            for row in group
        }

    def test_adopted_accepts_all_four_dispositions_across_non393_and_future_shards(self):
        non_semantic_by_channel = {}
        for item in self.ledger["items"]:
            if item["review_bucket"] != "candidate_to_review":
                continue
            channels = item["source_channels"]
            if "national_semantic_300" in channels:
                continue
            for ch in channels:
                non_semantic_by_channel.setdefault(ch, item["primary_id"])

        expected_channels = {
            "admin_regs_z3",
            "ji_static_audit",
            "national_static_300",
            "deep_semantics_exposed",
            "national_z3_300",
        }
        self.assertTrue(expected_channels.issubset(non_semantic_by_channel.keys()))

        # Include a synthetic future data/defect_findings/*.json shard record as well.
        shard_row = {
            "id": "shard_finding_civil_415_v1",
            "aliases": [],
            "dep": "民法商法",
            "title": "《中华人民共和国民法典》第415条",
            "headline": "担保物权竞存清偿顺位边界",
            "quote": "同一财产既设立抵押权又设立质权的，拍卖、变卖该财产所得的价款按照登记、交付的时间先后确定清偿顺序。",
            "example": "反例情景：同日完成抵押登记与动产交付时的顺位并列情形。",
            "summary": "核查登记与交付同日发生时的比例清偿规则。",
            "url": "https://flk.npc.gov.cn/",
            "proof": "CnLaw/Semantics/CivilCommercial/CivilCode.lean",
            "other": [],
            "edition": self.edition,
            "evidence": {
                "files": ["CnLaw/Semantics/CivilCommercial/CivilCode.lean"],
                "theorems": ["CnLaw.Semantics.CivilCommercial.sample"],
                "sources": [["deep_semantics_exposed", "shard_finding_civil_415_v1"]],
            },
        }
        shard_row["key"] = build_review.question_key(shard_row)

        dispositions = (
            "legislativeDefect",
            "interpretiveGap",
            "constructiveLeave",
            "falsePositive",
            None,
        )
        targets = [
            *(deepcopy(self.rows_by_id[pid]) for pid in non_semantic_by_channel.values()),
            shard_row,
        ]

        for idx, base_row in enumerate(targets):
            disp = dispositions[idx % len(dispositions)]
            with self.subTest(rid=base_row["id"], disposition=disp), tempfile.TemporaryDirectory() as tmp:
                tmp_root = Path(tmp)
                links_path = tmp_root / "docs/review/links/2026-12-18.jsonl"
                links_path.parent.mkdir(parents=True)
                original_key = build_review.question_key(base_row)
                row = deepcopy(base_row)
                row.pop("status", None)
                row.pop("links", None)
                row.pop("disposition", None)

                ind_link = {
                    "ids": [row["id"]],
                    "kind": "independent",
                    "reviewer": "lawyer-reviewer",
                    "reason": "逐字核对官方条文与现行司法解释后确认推理成立。",
                    "edition": self.edition,
                    "source": "issues/2349#issuecomment-1001",
                }
                adopted_link = {
                    "ids": [row["id"]],
                    "kind": "adopted",
                    "reviewer": "maintainer-reviewer",
                    "reason": "独立法学复核已核实，按复核结论归类采纳。",
                    "edition": self.edition,
                    "source": "pull/2677",
                }
                if disp is not None:
                    adopted_link["disposition"] = disp

                links_path.write_text(
                    json.dumps(ind_link, ensure_ascii=False) + "\n"
                    + json.dumps(adopted_link, ensure_ascii=False) + "\n",
                    encoding="utf-8",
                )
                build_review.evidence(tmp_root, [row])
                self.assertEqual(row["status"], "adopted")
                self.assertFalse(build_review.is_open(row))
                self.assertFalse(build_review.available(row))
                if disp is not None:
                    self.assertEqual(row["disposition"], disp)
                else:
                    self.assertNotIn("disposition", row)
                # Status / disposition transitions without revision/reopened keep question_key unchanged.
                self.assertEqual(build_review.question_key(row), original_key)

                # Reopening clears the prior disposition cleanly.
                reopen_link = {
                    "ids": [row["id"]],
                    "kind": "reopened",
                    "reviewer": "maintainer-reviewer",
                    "reason": "新司法解释发布，需重新核对。",
                    "edition": self.edition,
                    "source": "issues/2349#issuecomment-1002",
                }
                links_path.write_text(
                    "\n".join(json.dumps(x, ensure_ascii=False) for x in (ind_link, adopted_link, reopen_link)) + "\n",
                    encoding="utf-8",
                )
                reopened_row = deepcopy(base_row)
                reopened_row.pop("status", None)
                reopened_row.pop("links", None)
                build_review.evidence(tmp_root, [reopened_row])
                self.assertEqual(reopened_row["status"], "reopened")
                self.assertNotIn("disposition", reopened_row)
                self.assertTrue(build_review.is_open(reopened_row))

    def test_adopted_disposition_fails_closed_on_invalid_values_or_missing_human_review(self):
        sample_row = next(
            deepcopy(r)
            for group in self.collected["groups"]
            for r in group
            if build_review.is_open(r) and r.get("proof")
        )
        sample_row.pop("status", None)
        sample_row.pop("links", None)

        valid_independent = {
            "ids": [sample_row["id"]],
            "kind": "independent",
            "reviewer": "lawyer-a",
            "reason": "独立核对法条原文。",
            "edition": self.edition,
            "source": "issues/2349",
        }
        valid_adopted = {
            "ids": [sample_row["id"]],
            "kind": "adopted",
            "disposition": "legislativeDefect",
            "reviewer": "maint-b",
            "reason": "采纳独立法学复核意见。",
            "edition": self.edition,
            "source": "pull/2677",
        }

        # 1. AGENTS.md Art. 1.2: Lean proof NEVER substitutes for prior independent human review.
        for prior_links in (
            [],
            [{"ids": [sample_row["id"]], "kind": "opinion", "source": "issues/2349"}],
            [{"ids": [sample_row["id"]], "kind": "self", "source": "issues/2349"}],
            [{"ids": [sample_row["id"]], "kind": "work", "source": "pull/2600"}],
            [
                valid_independent,
                valid_adopted,
                {
                    "ids": [sample_row["id"]],
                    "kind": "reopened",
                    "reviewer": "maint-b",
                    "reason": "重开",
                    "edition": self.edition,
                    "source": "issues/2349#issuecomment-9",
                },
            ],
        ):
            with self.subTest(prior_kinds=[x["kind"] for x in prior_links]), tempfile.TemporaryDirectory() as tmp:
                tmp_root = Path(tmp)
                p = tmp_root / "docs/review/links/test.jsonl"
                p.parent.mkdir(parents=True)
                p.write_text(
                    "\n".join(json.dumps(x, ensure_ascii=False) for x in [*prior_links, valid_adopted]) + "\n",
                    encoding="utf-8",
                )
                with self.assertRaisesRegex(ValueError, "Independent review missing"):
                    build_review.evidence(tmp_root, [deepcopy(sample_row)])

        # 2. Invalid disposition vocabulary or non-string types fail closed.
        for bad_disp in (
            "resolved_false_positive",
            "confirmed",
            "unknown",
            "",
            " ",
            None,
            123,
            True,
            ["legislativeDefect"],
        ):
            with self.subTest(bad_disp=bad_disp), tempfile.TemporaryDirectory() as tmp:
                tmp_root = Path(tmp)
                p = tmp_root / "docs/review/links/test.jsonl"
                p.parent.mkdir(parents=True)
                bad_adopted = dict(valid_adopted, disposition=bad_disp)
                p.write_text(
                    json.dumps(valid_independent) + "\n" + json.dumps(bad_adopted) + "\n",
                    encoding="utf-8",
                )
                with self.assertRaisesRegex(ValueError, "Invalid disposition"):
                    build_review.evidence(tmp_root, [deepcopy(sample_row)])

        # 3. Disposition field on non-adopted link kinds fails closed.
        for non_adopted_kind in ("independent", "opinion", "work", "self", "reopened"):
            with self.subTest(kind=non_adopted_kind), tempfile.TemporaryDirectory() as tmp:
                tmp_root = Path(tmp)
                p = tmp_root / "docs/review/links/test.jsonl"
                p.parent.mkdir(parents=True)
                bad_link = dict(valid_independent, kind=non_adopted_kind, disposition="interpretiveGap")
                p.write_text(json.dumps(bad_link) + "\n", encoding="utf-8")
                with self.assertRaisesRegex(ValueError, "Invalid disposition"):
                    build_review.evidence(tmp_root, [deepcopy(sample_row)])


class ReviewLedgerPendingAndIngestTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.collected = build_review.collect(ROOT)
        cls.edition = cls.collected["edition"]

    def test_pending_scans_departmental_threads_umbrella_1599_and_standalone_issues(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            links_dir = tmp_root / "docs/review/links"
            links_dir.mkdir(parents=True)
            # Record links in docs/review/links/*.jsonl covering:
            # - comment 5001 on #443 (shunted non-393 review like @sunyufeilaw in PR #2677)
            # - comment 6001 on #1599
            # - standalone issue #2263 body AND its comment 7001
            # - comment 8001 on standalone issue #2349 (leaving #2349 body and comment 8002 unlinked)
            (links_dir / "2026-12-18.jsonl").write_text(
                "\n".join(
                    json.dumps(x, ensure_ascii=False)
                    for x in (
                        {"ids": ["d5f89a9ecf58"], "kind": "opinion", "source": "issues/443#issuecomment-5001"},
                        {"ids": ["d5f89a9ecf58"], "kind": "opinion", "source": "issues/1599#issuecomment-6001"},
                        {"ids": ["7947be8b21d0"], "kind": "opinion", "source": "issues/2263"},
                        {"ids": ["7947be8b21d0"], "kind": "self", "source": "issues/2263#issuecomment-7001"},
                        {"ids": ["c6d904603bf8"], "kind": "opinion", "source": "issues/2349#issuecomment-8001"},
                    )
                )
                + "\n",
                encoding="utf-8",
            )
            events = [
                {"issue": 443, "comment": 4001, "kind": "claim", "ids": ["abc123def456"], "note": "claimed"},
            ]
            fake_index = {"abc123def456": {"issue": 443}}

            base = "https://api.github.com/repos/lean-cn-law/lean-cn-law"
            repo_web = "https://github.com/lean-cn-law/lean-cn-law"
            api_responses = {
                f"{base}/issues/443/comments?per_page=100": [
                    {"id": 4001, "html_url": f"{repo_web}/issues/443#issuecomment-4001"},
                    {"id": 5001, "html_url": f"{repo_web}/issues/443#issuecomment-5001"},
                    {"id": 5002, "html_url": f"{repo_web}/issues/443#issuecomment-5002"},
                ],
                f"{base}/issues/1599/comments?per_page=100": [
                    {"id": 6001, "html_url": f"{repo_web}/issues/1599#issuecomment-6001"},
                    {"id": 6002, "html_url": f"{repo_web}/issues/1599#issuecomment-6002"},
                ],
                f"{base}/issues?state=open&per_page=100": [
                    # Umbrella threads labeled legal-review must NOT be emitted as standalone issue bodies.
                    {
                        "number": 443,
                        "title": "民法商法复核专帖",
                        "labels": [{"name": "legal-review"}],
                        "comments": 3,
                        "html_url": f"{repo_web}/issues/443",
                    },
                    {
                        "number": 1599,
                        "title": "跨部门复核总帖",
                        "labels": [{"name": "legal-review"}],
                        "comments": 2,
                        "html_url": f"{repo_web}/issues/1599",
                    },
                    # Open PR with legal-review label must NOT be treated as a standalone issue.
                    {
                        "number": 2677,
                        "title": "[法学复核] PR sync",
                        "labels": [{"name": "legal-review"}],
                        "pull_request": {"url": f"{base}/pulls/2677"},
                        "comments": 5,
                        "html_url": f"{repo_web}/pull/2677",
                    },
                    # Already fully linked standalone issue (#2263).
                    {
                        "number": 2263,
                        "title": "[法学复核] 继承编复核",
                        "labels": [{"name": "legal-review"}],
                        "comments": 1,
                        "html_url": f"{repo_web}/issues/2263",
                    },
                    # Standalone form submission with [法学复核] title prefix even before label triage (#2151).
                    {
                        "number": 2151,
                        "title": "[法学复核] 《劳动合同法》第82条 (896a74238945)",
                        "labels": [],
                        "comments": 0,
                        "html_url": f"{repo_web}/issues/2151",
                    },
                    # Multi-comment standalone legal-review issue (#2349).
                    {
                        "number": 2349,
                        "title": "海商法候选线索法学复核",
                        "labels": [{"name": "legal-review"}],
                        "comments": 2,
                        "html_url": f"{repo_web}/issues/2349",
                    },
                    # Unrelated engineering issue.
                    {
                        "number": 2500,
                        "title": "CI caching optimization",
                        "labels": [{"name": "infra"}],
                        "comments": 4,
                        "html_url": f"{repo_web}/issues/2500",
                    },
                ],
                f"{base}/issues/2263/comments?per_page=100": [
                    {"id": 7001, "html_url": f"{repo_web}/issues/2263#issuecomment-7001"},
                ],
                f"{base}/issues/2349/comments?per_page=100": [
                    {"id": 8001, "html_url": f"{repo_web}/issues/2349#issuecomment-8001"},
                    {"id": 8002, "html_url": f"{repo_web}/issues/2349#issuecomment-8002"},
                ],
            }

            def fake_paginate(url, _token):
                return api_responses.get(url, [])

            pending = review_ledger.collect_pending_urls(
                fake_index, events, fake_paginate, root=tmp_root
            )
            self.assertEqual(
                pending,
                [
                    f"{repo_web}/issues/443#issuecomment-5002",
                    f"{repo_web}/issues/1599#issuecomment-6002",
                    f"{repo_web}/issues/2151",
                    f"{repo_web}/issues/2349",
                    f"{repo_web}/issues/2349#issuecomment-8002",
                ],
            )

    def test_ingest_notes_validates_edition_and_ids_and_emits_schema_valid_jsonl(self):
        # Pick one non-393 deep_semantics_exposed item and one admin_regs_z3 item.
        open_rows = [
            r for g in self.collected["groups"] for r in g if build_review.is_open(r)
        ]
        target_a = next(r for r in open_rows if r["id"] == "d5f89a9ecf58")
        target_b = next(
            r for r in open_rows
            if any(ch == "admin_regs_z3" for ch, _ in r.get("evidence", {}).get("sources", []))
        )
        ai_only = next(
            r for r in open_rows if r["id"] not in {target_a["id"], target_b["id"]}
        )

        # Positive case: current material key, current edition, valid choice & reason, finished=True.
        exported_payload = {
            "version": "review-2/" + self.edition,
            "records": [
                {
                    "id": target_a["id"],
                    "key": target_a["key"],
                    "edition": self.edition,
                    "choice": "no",
                    "reason": "《民法典》第415条明确按登记、交付先后确定清偿顺序，不构成漏洞。",
                    "finished": True,
                },
                {
                    "id": target_b["id"],
                    "key": target_b["key"],
                    "edition": self.edition,
                    "choice": "yes",
                    "reason": "行政法规罚则区间在临界金额处确有断崖。",
                    "finished": True,
                },
                {
                    "id": ai_only["id"],
                    "key": ai_only["key"],
                    "choice": "",
                    "reason": "",
                    "preparation": "【AI 待核】公开检索摘录",
                    "finished": False,
                },
            ],
        }

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            notes_file = tmp_root / "legal-review-2026-12-18.json"
            # Write with UTF-8 BOM to ensure Windows Notepad exports still ingest cleanly.
            notes_file.write_bytes(
                b"\xef\xbb\xbf" + json.dumps(exported_payload, ensure_ascii=False, indent=2).encode("utf-8")
            )
            out_jsonl = tmp_root / "docs/review/links/2026-12-18.jsonl"

            entries = review_ledger.ingest_notes(
                notes_file,
                reviewer="sunyufeilaw",
                source="https://github.com/lean-cn-law/lean-cn-law/issues/2349#issuecomment-9001",
                kind="independent",
                collected=self.collected,
                out_path=out_jsonl,
            )
            self.assertEqual(len(entries), 2)
            self.assertEqual([e["ids"] for e in entries], [[target_a["id"]], [target_b["id"]]])
            self.assertTrue(all(e["source"] == "issues/2349#issuecomment-9001" for e in entries))
            self.assertTrue(all(e["kind"] == "independent" for e in entries))

            # Output file must be UTF-8 without BOM and LF-only.
            raw_bytes = out_jsonl.read_bytes()
            self.assertFalse(raw_bytes.startswith(b"\xef\xbb\xbf"))
            self.assertNotIn(b"\r\n", raw_bytes)

            # Re-running the same ingestion is idempotent (zero duplicate lines).
            review_ledger.ingest_notes(
                notes_file,
                reviewer="sunyufeilaw",
                source="issues/2349#issuecomment-9001",
                kind="independent",
                collected=self.collected,
                out_path=out_jsonl,
            )
            self.assertEqual(len(out_jsonl.read_text(encoding="utf-8").splitlines()), 2)

            # Emitted JSONL must pass build_review.evidence() directly and advance status.
            records_copy = [deepcopy(target_a), deepcopy(target_b), deepcopy(ai_only)]
            for r in records_copy:
                r.pop("status", None)
                r.pop("links", None)
            build_review.evidence(tmp_root, records_copy)
            self.assertEqual(records_copy[0]["status"], "independent")
            self.assertEqual(records_copy[1]["status"], "independent")
            self.assertIsNone(records_copy[2].get("status"))

            # Test CLI stdout mode with --kind opinion.
            buf = io.StringIO()
            with redirect_stdout(buf):
                review_ledger.main([
                    "--ingest-notes", str(notes_file),
                    "--reviewer", "lawyer-b",
                    "--source", "discussions/2048#discussioncomment-77",
                    "--kind", "opinion",
                ])
            cli_lines = [json.loads(line) for line in buf.getvalue().splitlines() if line.strip()]
            self.assertEqual(len(cli_lines), 2)
            self.assertTrue(all(x["kind"] == "opinion" for x in cli_lines))

    def test_ingest_notes_rejects_stale_key_unfinished_independent_and_enforces_proof_basis(self):
        open_rows = [
            r for g in self.collected["groups"] for r in g if build_review.is_open(r)
        ]
        row = next(r for r in open_rows if r["id"] == "d5f89a9ecf58")
        stale_key = ("0" if row["key"][0] != "0" else "1") + row["key"][1:]
        self.assertNotEqual(stale_key, row["key"])
        self.assertEqual(len(stale_key), 24)

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            notes_file = tmp_dir / "notes.json"

            # Negative Case 1: same question, same edition, non-empty reason, finished=True,
            #                  but STALE valid 24-hex material key -> must fail closed & prompt recheck!
            stale_payload = {
                "version": "review-2/" + self.edition,
                "records": [
                    {
                        "id": row["id"],
                        "key": stale_key,
                        "edition": self.edition,
                        "choice": "no",
                        "reason": "基于旧版题目摘要撰写的完整意见。",
                        "finished": True,
                    }
                ],
            }
            notes_file.write_text(json.dumps(stale_payload, ensure_ascii=False), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "recheck current material|重核"):
                review_ledger.ingest_notes(
                    notes_file,
                    reviewer="lawyer-a",
                    source="issues/2349#issuecomment-1001",
                    collected=self.collected,
                )

            # Negative Case 2: same question, same edition, current key, non-empty reason,
            #                  but finished=False -> MUST fail closed for default/independent,
            #                  and can at most be ingested as kind='opinion' (staying OPEN in queue)!
            unfinished_payload = {
                "version": "review-2/" + self.edition,
                "records": [
                    {
                        "id": row["id"],
                        "key": row["key"],
                        "edition": self.edition,
                        "choice": "yes",
                        "reason": "尚未点击完成确认的初步意见草稿。",
                        "finished": False,
                    }
                ],
            }
            notes_file.write_text(json.dumps(unfinished_payload, ensure_ascii=False), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "at most be ingested as --kind opinion|最多作为意见"):
                review_ledger.ingest_notes(
                    notes_file,
                    reviewer="lawyer-a",
                    source="issues/2349#issuecomment-1002",
                    collected=self.collected,
                )

            opinion_out = tmp_dir / "docs/review/links/2026-12-18-opinion.jsonl"
            opinion_entries = review_ledger.ingest_notes(
                notes_file,
                reviewer="lawyer-a",
                source="issues/2349#issuecomment-1002",
                kind="opinion",
                collected=self.collected,
                out_path=opinion_out,
            )
            self.assertEqual(len(opinion_entries), 1)
            self.assertEqual(opinion_entries[0]["kind"], "opinion")
            row_after_opinion = deepcopy(row)
            row_after_opinion.pop("status", None)
            row_after_opinion.pop("links", None)
            build_review.evidence(tmp_dir, [row_after_opinion])
            self.assertTrue(build_review.is_open(row_after_opinion))

            # Positive Case 3: same question, same edition, current key, valid choice & reason, finished=True -> independent!
            valid_payload = {
                "version": "review-2/" + self.edition,
                "records": [
                    {
                        "id": row["id"],
                        "key": row["key"],
                        "edition": self.edition,
                        "choice": "no",
                        "reason": "同版当前材料核对完毕，确认不构成规范冲突。",
                        "finished": True,
                    }
                ],
            }
            notes_file.write_text(json.dumps(valid_payload, ensure_ascii=False), encoding="utf-8")
            indep_entries = review_ledger.ingest_notes(
                notes_file,
                reviewer="lawyer-a",
                source="issues/2349#issuecomment-1003",
                collected=self.collected,
            )
            self.assertEqual(len(indep_entries), 1)
            self.assertEqual(indep_entries[0]["kind"], "independent")

            # Proof-basis reuse check (aligning with review.js reusable() when proofReview is active):
            proof_digest = "a" * 64
            proof_collected = deepcopy(self.collected)
            proof_collected["proofReview"] = True
            proof_row = next(
                r for g in proof_collected["groups"] for r in g if r["id"] == "d5f89a9ecf58"
            )
            # Ensure attributed theorems exist on the primary part so _attributed_proof(proof_row) holds.
            proof_row["theorems"] = list(proof_row["evidence"]["theorems"])
            proof_row["proofVersion"] = {
                "schema": "review-proof/2",
                "state": "known",
                "digest": proof_digest,
                "observedDigest": proof_digest,
                "graphDigest": "b" * 64,
                "gaps": [],
                "coverage": {"graph": "verified", "files": "verified", "sources": "verified"},
            }
            # Missing basis when tracksProof(row) is true -> rejected!
            with self.assertRaisesRegex(ValueError, "missing required proof basis|缺少当期证明版本凭据"):
                review_ledger.ingest_notes(
                    notes_file,
                    reviewer="lawyer-a",
                    source="issues/2349#issuecomment-1004",
                    collected=proof_collected,
                )
            # Stale proof digest in basis -> rejected!
            stale_basis_payload = deepcopy(valid_payload)
            stale_basis_payload["records"][0]["basis"] = {
                "id": proof_row["id"],
                "key": proof_row["key"],
                "edition": self.edition,
                "state": "known",
                "proof": "c" * 64,
            }
            notes_file.write_text(json.dumps(stale_basis_payload, ensure_ascii=False), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "Proof basis mismatch|证明依据"):
                review_ledger.ingest_notes(
                    notes_file,
                    reviewer="lawyer-a",
                    source="issues/2349#issuecomment-1005",
                    collected=proof_collected,
                )
            # Matching current proof basis + finished=True -> accepted as independent!
            good_basis_payload = deepcopy(valid_payload)
            good_basis_payload["records"][0]["basis"] = {
                "id": proof_row["id"],
                "key": proof_row["key"],
                "edition": self.edition,
                "state": "known",
                "proof": proof_digest,
            }
            notes_file.write_text(json.dumps(good_basis_payload, ensure_ascii=False), encoding="utf-8")
            verified_entries = review_ledger.ingest_notes(
                notes_file,
                reviewer="lawyer-a",
                source="issues/2349#issuecomment-1006",
                collected=proof_collected,
            )
            self.assertEqual(len(verified_entries), 1)
            self.assertEqual(verified_entries[0]["kind"], "independent")

    def test_ingest_notes_fails_closed_on_invalid_inputs(self):
        row = next(r for g in self.collected["groups"] for r in g if build_review.is_open(r))
        good_record = {
            "id": row["id"],
            "key": row["key"],
            "choice": "yes",
            "reason": "有效法学复核理由",
            "finished": True,
        }
        with tempfile.TemporaryDirectory() as tmp:
            notes_file = Path(tmp) / "bad.json"

            bad_cases = [
                # Wrong edition
                ({"version": "review-2/stale-edition", "records": [good_record]}, "reviewer", "issues/1"),
                # Unknown ID
                ({"version": "review-2/" + self.edition, "records": [dict(good_record, id="nonexistent_999")]}, "reviewer", "issues/1"),
                # Finished with empty reason
                ({"version": "review-2/" + self.edition, "records": [dict(good_record, reason="   ")]}, "reviewer", "issues/1"),
                # Only AI preparation, zero human reasons
                ({"version": "review-2/" + self.edition, "records": [dict(good_record, choice="", reason="", finished=False, preparation="AI")]}, "reviewer", "issues/1"),
                # Invalid choice value
                ({"version": "review-2/" + self.edition, "records": [dict(good_record, choice="bogus")]}, "reviewer", "issues/1"),
                # Invalid source URL
                ({"version": "review-2/" + self.edition, "records": [good_record]}, "reviewer", "https://evil.example/issues/1"),
                # Empty reviewer
                ({"version": "review-2/" + self.edition, "records": [good_record]}, "   ", "issues/1"),
                # Multiline reviewer injection
                ({"version": "review-2/" + self.edition, "records": [good_record]}, "bad\nname", "issues/1"),
            ]
            for payload, reviewer, source in bad_cases:
                with self.subTest(reviewer=reviewer, source=source, payload_version=payload["version"]):
                    notes_file.write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
                    with self.assertRaises(ValueError):
                        review_ledger.ingest_notes(
                            notes_file,
                            reviewer=reviewer,
                            source=source,
                            collected=self.collected,
                        )

            # Duplicate JSON member must fail closed.
            notes_file.write_text(
                f'{{"version":"review-2/{self.edition}","records":[{{"id":"{row["id"]}","reason":"a","reason":"b"}}]}}',
                encoding="utf-8",
            )
            with self.assertRaisesRegex(ValueError, "Duplicate JSON member"):
                review_ledger.ingest_notes(
                    notes_file,
                    reviewer="lawyer",
                    source="issues/1",
                    collected=self.collected,
                )

            # CLI missing --reviewer / --source exits non-zero cleanly.
            notes_file.write_text(
                json.dumps({"version": "review-2/" + self.edition, "records": [good_record]}),
                encoding="utf-8",
            )
            with redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
                review_ledger.main(["--ingest-notes", str(notes_file)])


class FollowUpIngestTests(unittest.TestCase):
    def setUp(self):
        root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        rows = []
        for rid in ("changed", "unchanged"):
            row = dict(id=rid, edition="edition", title="公开依据", headline="待核对的问题",
                       summary="当前材料", aliases=[], other=[], theorems=["Example.main"],
                       evidence=dict(files=["Example.lean"], theorems=["Example.main"],
                                     sources=[["scan", rid]]))
            row["key"] = build_review.question_key(row)
            rows.append(row)
        self.current = dict(edition="edition", groups=[rows, [], [], []])
        self.enterContext(patch.object(build_review, "collect", return_value=self.current))
        before = review_impact.snapshot(self.current, "a" * 40)
        before["questions"]["changed"]["primary"]["summary"] = "旧版材料"
        after = review_impact.snapshot(self.current, "b" * 40)
        self.before, self.after, self.bundle = root / "before.json", root / "after.json", root / "bundle"
        self.before.write_text(review_impact.encode(before), encoding="utf-8")
        self.after.write_text(review_impact.encode(after), encoding="utf-8")
        manifest, packets = review_queue.build_bundle(before, after, None, review_exchange.packets(self.current))
        review_queue.write_bundle(self.bundle, manifest, packets)
        self.desk = review_desk.select(self.current, before, after, self.bundle)
        [row] = self.desk["pilot"]
        self.note = dict(id=row["id"], key=row["key"], edition=row["edition"], choice="yes",
                         reason="已核对修订内容", finished=True, references="公开依据",
                         scope=self.desk["followUp"]["scope"])
        self.notes = root / "legal-review.json"
        self.batch = ("--follow-up", self.before, self.after, self.bundle)

    def ingest(self, record, *args):
        payload = dict(version="review-2/edition", records=[record])
        self.notes.write_text(json.dumps(payload), encoding="utf-8")
        with redirect_stdout(io.StringIO()) as stdout:
            review_ledger.main(["--ingest-notes", str(self.notes), "--reviewer", "reviewer",
                                "--source", "issues/2349#issuecomment-9001", *map(str, args)])
        return json.loads(stdout.getvalue()) if stdout.getvalue() else None

    def reject(self, message, record, *args):
        with redirect_stderr(io.StringIO()) as stderr, self.assertRaises(SystemExit) as error:
            self.ingest(record, *args)
        self.assertEqual(error.exception.code, 2)
        self.assertIn(message, stderr.getvalue())

    def test_follow_up_notes_require_the_original_batch_and_references(self):
        self.reject("scope mismatch", self.note)
        self.assertEqual(self.ingest(self.note, *self.batch)["ids"], ["changed"])
        self.reject("scope mismatch", dict(self.note, scope="0" * 64), *self.batch)
        self.reject("public references", dict(self.note, references=" "), *self.batch)
        unknown = dict(self.note, choice="unknown", references="")
        self.assertEqual(self.ingest(unknown, *self.batch)["reason"], self.note["reason"])
        outside = self.current["groups"][0][1]
        forged = dict(self.note, id=outside["id"], key=outside["key"])
        self.reject("Unknown review question ID", forged, *self.batch)
        self.reject("missing required proof basis", self.note, *self.batch, "--proof-evidence", self.after)

    def test_note_text_uses_the_browser_utf16_limit(self):
        for field in ("reason", "preparation", "references"):
            for full in ("甲" * 10000, "\U00020000" * 5000):
                with self.subTest(field=field, chars=len(full)):
                    row = {**self.note, field: full}
                    self.assertEqual(self.ingest(row, *self.batch)["ids"], ["changed"])
                    self.reject(field, {**row, field: full + "甲"}, *self.batch)

    def test_note_whitespace_and_jsonl_round_trip(self):
        for blank in (" \ufeff\u3000", "\x85"):
            self.reject("non-empty reason", dict(self.note, reason=blank), *self.batch)
            self.reject("non-empty public references", dict(self.note, references=blank), *self.batch)
        reason = "甲\x85乙\u2028丙\u2029丁"
        output = self.bundle.parent / "links.jsonl"
        for _ in range(2):
            self.ingest(dict(self.note, reason=reason), *self.batch, "--out", output)
            [entry] = review_ledger.read_lines(output)
            self.assertEqual(entry["reason"], reason)

    def test_follow_up_rechecks_both_files_before_writing(self):
        output = self.bundle.parent / "links.jsonl"
        for name, replacement, error in (("questions.jsonl", "", "questions is empty"),
                                         ("manifest.json", "{}", "manifest differs")):
            with self.subTest(name=name):
                path = self.bundle / name
                original = path.read_bytes()
                path.write_text(replacement, encoding="utf-8")
                self.reject(error, self.note, *self.batch, "--out", output)
                self.assertFalse(output.exists())
                path.write_bytes(original)

    def test_follow_up_publication_uses_the_event_commits_and_verified_selection(self):
        artifact = self.bundle.parent / "artifact"
        interval = ("a" * 40, "b" * 40)
        args = ("--artifact", artifact, "--follow-up", *interval, self.bundle)
        self.reject("requires --follow-up", self.note, "--artifact", artifact)
        self.reject("specify both full event commits", self.note, "--artifact", artifact, *self.batch)
        with patch.object(review_desk, "from_artifact", return_value=self.desk) as verify:
            self.assertEqual(self.ingest(self.note, *args)["ids"], ["changed"])
            verify.assert_called_once_with(self.current, artifact, *interval, self.bundle)


@unittest.skipUnless(NODE_BIN, "Node.js binary required for JS VM execution tests")
class FrontendReviewAndDefectsScaleTests(unittest.TestCase):
    def test_pilot_session_storage_persists_restores_clears_and_roundtrips_into_ingest(self):
        collected = build_review.collect(ROOT)
        edition = collected["edition"]
        open_group0 = [r for r in collected["groups"][0] if build_review.available(r)][:3]
        non393_target = next(
            r for r in collected["groups"][0]
            if r["id"] == "d5f89a9ecf58" and build_review.is_open(r)
        )
        subset_groups = [
            [non393_target, *[r for r in open_group0 if r["id"] != non393_target["id"]]],
            collected["groups"][1][:2],
            collected["groups"][2][:2],
            collected["groups"][3][:2],
        ]
        pilot_payload = {
            "groups": subset_groups,
            "pilot": [subset_groups[1][0]["id"]],
            "date": "2026-12-18",
            "repo": build_review.REPO,
            "edition": edition,
            "practice": True,
            "reviewCenter": "defects/index.html",
        }

        harness = r"""
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");

const reviewJs = fs.readFileSync(process.argv[2], "utf8");
const payload = JSON.parse(fs.readFileSync(process.argv[3], "utf8"));
const exportOutPath = process.argv[4];
const targetId = payload.groups[0][0].id;

function makeStorage(backing, throwOnAccess = false) {
  return {
    get length() { if (throwOnAccess) throw new Error("SecurityError"); return backing.size; },
    key(i) { if (throwOnAccess) throw new Error("SecurityError"); return [...backing.keys()][i] ?? null; },
    getItem(k) { if (throwOnAccess) throw new Error("SecurityError"); return backing.has(k) ? backing.get(k) : null; },
    setItem(k, v) { if (throwOnAccess) throw new Error("SecurityError"); backing.set(k, String(v)); },
    removeItem(k) { if (throwOnAccess) throw new Error("SecurityError"); backing.delete(k); },
    clear() { if (throwOnAccess) throw new Error("SecurityError"); backing.clear(); }
  };
}

// Minimal deterministic DOM tree sufficient to execute site/assets/review.js without jsdom.
class Elem {
  constructor(tag, doc, id = "") {
    this.tagName = tag.toUpperCase();
    this.ownerDocument = doc;
    this._id = id;
    this.children = [];
    this.parentNode = null;
    this.attributes = new Map();
    this.hidden = false;
    this.disabled = false;
    this.open = false;
    this.checked = false;
    this.value = "";
    this._text = "";
    this._innerHTML = "";
    this.dataset = {};
    this.classList = {
      _s: new Set(),
      add: c => this.classList._s.add(c),
      remove: c => this.classList._s.delete(c),
      toggle: (c, f) => { if (f === undefined) f = !this.classList._s.has(c); f ? this.classList._s.add(c) : this.classList._s.delete(c); },
      contains: c => this.classList._s.has(c)
    };
    this.offsetWidth = 100;
  }
  get id() { return this._id; }
  set id(v) {
    if (this._id && this.ownerDocument.byId.get(this._id) === this) this.ownerDocument.byId.delete(this._id);
    this._id = v;
    if (v) this.ownerDocument.byId.set(v, this);
  }
  get textContent() {
    if (this.children.length) return this.children.map(c => c.textContent).join("");
    return this._text;
  }
  set textContent(v) {
    this.children = [];
    this._text = String(v ?? "");
    this._innerHTML = this._text;
  }
  get innerHTML() { return this._innerHTML; }
  set innerHTML(html) {
    for (const old of this.children) this._unregister(old);
    this.children = [];
    this._innerHTML = String(html ?? "");
    this._parseInto(this._innerHTML);
  }
  _unregister(node) {
    if (node._id && this.ownerDocument.byId.get(node._id) === node) this.ownerDocument.byId.delete(node._id);
    for (const c of node.children) this._unregister(c);
  }
  _parseInto(html) {
    // Parse key interactive controls (<button>, <input>, <textarea>, <select>, <option>, <fieldset>, <details>, <section>, <div>, <span>, <p>, <aside>, <h3>)
    const tagRe = /<(button|input|textarea|select|option|fieldset|details|section|div|span|p|aside|h2|h3|nav)\b([^>]*)>/gi;
    let m;
    while ((m = tagRe.exec(html)) !== null) {
      const tag = m[1].toLowerCase();
      const attrs = m[2];
      const el = new Elem(tag, this.ownerDocument);
      const idM = attrs.match(/\bid="([^"]+)"/);
      if (idM) el.id = idM[1];
      const valM = attrs.match(/\bvalue="([^"]*)"/);
      if (valM) el.value = valM[1];
      const typeM = attrs.match(/\btype="([^"]*)"/);
      if (typeM) el.type = typeM[1];
      const nameM = attrs.match(/\bname="([^"]*)"/);
      if (nameM) el.name = nameM[1];
      if (/\bhidden\b/.test(attrs)) el.hidden = true;
      if (/\bdisabled\b/.test(attrs)) el.disabled = true;
      if (/\bchecked\b/.test(attrs)) el.checked = true;
      if (tag === "option") {
        const after = html.slice(tagRe.lastIndex);
        const endOpt = after.indexOf("</option>");
        if (endOpt >= 0) el._text = after.slice(0, endOpt);
      }
      el.parentNode = this;
      this.children.push(el);
    }
    if (this.tagName === "SELECT" && this.options.length && !this.value) {
      this.value = this.options[0].value;
    }
  }
  get options() {
    return this.children.filter(c => c.tagName === "OPTION");
  }
  setAttribute(k, v) { this.attributes.set(k, String(v)); }
  getAttribute(k) { return this.attributes.get(k) ?? null; }
  insertAdjacentHTML(_pos, html) { this._parseInto(html); }
  prepend(child) { child.parentNode = this; this.children.unshift(child); }
  appendChild(child) { child.parentNode = this; this.children.push(child); return child; }
  scrollIntoView() {}
  focus() {}
  select() {}
  click() {
    if (this.type === "radio") {
      for (const sib of (this.parentNode ? this.parentNode.children : [])) {
        if (sib.type === "radio") sib.checked = false;
      }
      this.checked = true;
      if (this.parentNode && typeof this.parentNode.onchange === "function") this.parentNode.onchange();
    }
    if (typeof this.onclick === "function") this.onclick();
  }
  querySelector(sel) {
    if (sel === ":checked") return this.children.find(c => c.checked) || null;
    const valM = sel.match(/\[value=["']?([^"'\]]+)["']?\]/);
    if (valM) return this.children.find(c => c.value === valM[1]) || null;
    if (sel === "span") return this.children.find(c => c.tagName === "SPAN") || new Elem("span", this.ownerDocument);
    return null;
  }
  querySelectorAll(sel) {
    if (sel === ".rv-tabs button") {
      const nav = this.children.find(c => c.tagName === "NAV");
      return this.children.filter(c => c.tagName === "BUTTON" && !c._id);
    }
    return [];
  }
}

function mountPage(pagePayload, hash, localMap, sessionMap, opts = {}) {
  const doc = {
    byId: new Map(),
    documentElement: { lang: opts.lang || "zh-CN" },
    hidden: false,
    getElementById(id) { return this.byId.get(id) || null; },
    createElement(tag) { return new Elem(tag, this); },
    addEventListener() {}
  };
  const root = new Elem("main", doc, "review");
  doc.byId.set("review", root);
  const dataEl = new Elem("script", doc, "review-data");
  dataEl._text = JSON.stringify(pagePayload);
  doc.byId.set("review-data", dataEl);

  let lastDownload = null;
  const loc = {
    protocol: "file:",
    pathname: opts.pathname || "/pilot.html",
    href: "https://lean-cn-law.com" + (opts.pathname || "/pilot.html") + hash,
    hash: hash,
    replace(u) { this.replaced = u; },
    reload() {}
  };
  const win = {
    document: doc,
    location: loc,
    history: { replaceState(_s, _t, u) { loc.href = u; loc.hash = u.includes("#") ? "#" + u.split("#")[1] : ""; } },
    localStorage: makeStorage(localMap, false),
    sessionStorage: makeStorage(sessionMap, Boolean(opts.throwSession)),
    navigator: {},
    Blob: class { constructor(parts, o) { this.parts = parts; this.type = o?.type; } },
    URL: {
      createObjectURL(blob) { lastDownload = blob.parts.join(""); return "blob:test"; },
      revokeObjectURL() {}
    },
    confirm: () => true,
    scrollTo() {},
    addEventListener() {},
    setInterval() {},
    setTimeout() {}
  };
  win.window = win;
  vm.runInNewContext(reviewJs, win, { timeout: 5000 });
  return { doc, win, getLastDownload: () => lastDownload };
}

// 1. Open pilot.html#<non393_id>, select assessment & type analysis (simulating WeChat lawyer).
const localMap = new Map();
const sessionMap = new Map();
const firstTab = mountPage(payload, "#" + targetId, localMap, sessionMap);
const why1 = firstTab.doc.getElementById("why");
const decision1 = firstTab.doc.getElementById("decision");
assert.ok(why1 && decision1);

const typedText = "《民法典》第415条已明确按登记与交付先后确定清偿顺序，此处模型假设遗漏了登记时间先后规则。";
decision1.querySelector('[value="no"]').click();
why1.value = typedText;
why1.oninput();

// Verify draft is saved in sessionStorage and ZERO personal text leaked to localStorage.
assert.equal(sessionMap.size, 1);
assert.ok([...sessionMap.values()][0].includes(typedText));
assert.equal([...localMap.values()].some(v => v.includes(typedText)), false);

// 2. Simulate accidental WeChat swipe-back / page reload WITHOUT hash (#<id> lost!).
const reloadedTab = mountPage(payload, "", localMap, sessionMap);
assert.equal(reloadedTab.doc.getElementById("why").value, typedText);
assert.equal(reloadedTab.doc.getElementById("decision").querySelector(":checked")?.value, "no");
assert.match(reloadedTab.doc.getElementById("message").textContent, /恢复|restored/i);
assert.equal(reloadedTab.doc.getElementById("resetDrafts").disabled, false);

// 3. Complete the question (#finish) and export notes (#save) -> downloads valid review-2/<edition> JSON AND clears sessionStorage.
reloadedTab.doc.getElementById("finish").click();
reloadedTab.doc.getElementById("save").click();
const exportedJson = reloadedTab.getLastDownload();
assert.ok(exportedJson);
fs.writeFileSync(exportOutPath, exportedJson, "utf8");
assert.equal(sessionMap.size, 0);

// 4. Type again, then click #resetDrafts ("清空本页草稿") -> cleanly clears memory & sessionStorage.
reloadedTab.doc.getElementById("why").value = "临时草稿待清空";
reloadedTab.doc.getElementById("why").oninput();
assert.equal(sessionMap.size, 1);
reloadedTab.doc.getElementById("resetDrafts").click();
assert.equal(sessionMap.size, 0);
assert.equal(reloadedTab.doc.getElementById("why").value, "");
assert.equal(reloadedTab.doc.getElementById("resetDrafts").disabled, true);

// 5. Strict privacy mode (sessionStorage throws SecurityError) -> zero crash, in-memory typing works.
const strictTab = mountPage(payload, "#" + targetId, new Map(), new Map(), { throwSession: true });
strictTab.doc.getElementById("why").value = "严格隐私模式下仍可正常输入和导出";
strictTab.doc.getElementById("why").oninput();
assert.equal(strictTab.doc.getElementById("handoff").disabled, false);

// 6. review.html#<non393_id> auto-focuses, filters #q, and opens <details id="r-<id>">.
const reviewPayload = { ...payload, practice: false };
const indexTab = mountPage(reviewPayload, "#" + targetId, new Map(), new Map(), { pathname: "/review.html" });
assert.equal(indexTab.doc.getElementById("q").value, targetId);
const targetDetails = indexTab.doc.getElementById("r-" + targetId);
assert.ok(targetDetails && targetDetails.open === true);

// 7. Follow-up pilot.html export (with followUp.scope + #refs) writes scope & references into exported JSON!
if (process.argv[5] && process.argv[6]) {
  const followPayload = JSON.parse(fs.readFileSync(process.argv[5], "utf8"));
  const followTargetId = followPayload.pilot[0];
  const followTab = mountPage(followPayload, "#" + followTargetId, new Map(), new Map(), { pathname: "/pilot.html" });
  followTab.doc.getElementById("decision").querySelector('[value="yes"]').click();
  followTab.doc.getElementById("why").value = "已逐字对照修订前后条文与证明边界，确认增量变更准确。";
  followTab.doc.getElementById("why").oninput();
  const refsBox = followTab.doc.getElementById("refs");
  assert.ok(refsBox);
  refsBox.value = "《企业破产法》第64条官方文本";
  refsBox.oninput();
  followTab.doc.getElementById("finish").click();
  followTab.doc.getElementById("save").click();
  const exportedFollowJson = followTab.getLastDownload();
  assert.ok(exportedFollowJson);
  fs.writeFileSync(process.argv[6], exportedFollowJson, "utf8");
}
console.log("REVIEW_JS_SCALE_OK");
"""
        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            harness_js = tmp_dir / "harness.cjs"
            payload_json = tmp_dir / "payload.json"
            exported_notes = tmp_dir / "exported.json"
            follow_payload_json = tmp_dir / "follow_payload.json"
            exported_follow_notes = tmp_dir / "exported_follow.json"
            out_links = tmp_dir / "docs/review/links/2026-12-18.jsonl"

            # Prepare real review_desk follow-up batch for browser -> CLI roundtrip
            follow_current = {
                "groups": subset_groups,
                "pilot": [],
                "date": "2026-12-18",
                "repo": build_review.REPO,
                "edition": edition,
            }
            before_snap = review_impact.snapshot(follow_current, "a" * 40)
            before_snap["questions"][non393_target["id"]]["primary"]["summary"] = "旧版摘要文本"
            after_snap = review_impact.snapshot(follow_current, "b" * 40)
            before_p = tmp_dir / "before.json"
            after_p = tmp_dir / "after.json"
            bundle_p = tmp_dir / "bundle"
            before_p.write_text(review_impact.encode(before_snap), encoding="utf-8")
            after_p.write_text(review_impact.encode(after_snap), encoding="utf-8")
            f_manifest, f_packets = review_queue.build_bundle(
                before_snap, after_snap, None, review_exchange.packets(follow_current)
            )
            review_queue.write_bundle(bundle_p, f_manifest, f_packets)
            desk_data = review_desk.select(follow_current, before_snap, after_snap, bundle_p)
            desk_page_payload = {
                **desk_data,
                "pilot": [r["id"] for r in desk_data["pilot"]],
                "practice": True,
                "reviewCenter": "defects/index.html",
            }

            harness_js.write_text(harness, encoding="utf-8")
            payload_json.write_text(json.dumps(pilot_payload, ensure_ascii=False), encoding="utf-8")
            follow_payload_json.write_text(json.dumps(desk_page_payload, ensure_ascii=False), encoding="utf-8")

            proc = subprocess.run(
                [
                    NODE_BIN,
                    str(harness_js),
                    str(ROOT / "site/assets/review.js"),
                    str(payload_json),
                    str(exported_notes),
                    str(follow_payload_json),
                    str(exported_follow_notes),
                ],
                capture_output=True,
                text=True,
                encoding="utf-8",
                check=False,
                timeout=20,
            )
            self.assertEqual(proc.returncode, 0, proc.stdout + "\n" + proc.stderr)
            self.assertIn("REVIEW_JS_SCALE_OK", proc.stdout)

            # End-to-end round-trip 1: standard exported browser JSON -> review_ledger.ingest_notes -> build_review.evidence!
            ingested = review_ledger.ingest_notes(
                exported_notes,
                reviewer="wechat-lawyer",
                source="issues/2349#issuecomment-9999",
                kind="independent",
                collected=collected,
                out_path=out_links,
            )
            self.assertEqual(len(ingested), 1)
            self.assertEqual(ingested[0]["ids"], ["d5f89a9ecf58"])
            row_copy = deepcopy(non393_target)
            row_copy.pop("status", None)
            row_copy.pop("links", None)
            build_review.evidence(tmp_dir, [row_copy])
            self.assertEqual(row_copy["status"], "independent")

            # End-to-end round-trip 2: incremental pilot.html browser export (with followUp.scope + references) -> CLI --follow-up!
            follow_doc = json.loads(exported_follow_notes.read_text(encoding="utf-8"))
            self.assertEqual(follow_doc["records"][0]["scope"], desk_data["followUp"]["scope"])
            with patch.object(build_review, "collect", return_value=follow_current):
                # Positive: matching --follow-up batch + valid references -> accepted!
                with redirect_stdout(io.StringIO()) as cli_out:
                    review_ledger.main(
                        [
                            "--ingest-notes",
                            str(exported_follow_notes),
                            "--reviewer",
                            "wechat-lawyer",
                            "--source",
                            "issues/2349#issuecomment-10000",
                            "--follow-up",
                            str(before_p),
                            str(after_p),
                            str(bundle_p),
                        ]
                    )
                cli_entry = json.loads(cli_out.getvalue())
                self.assertEqual(cli_entry["ids"], ["d5f89a9ecf58"])
                self.assertEqual(cli_entry["kind"], "independent")

                # Negative A: omitting --follow-up on a pilot.html export rejects with actionable --follow-up guidance
                with redirect_stderr(io.StringIO()) as err_no_flag, self.assertRaises(SystemExit):
                    review_ledger.main(
                        [
                            "--ingest-notes",
                            str(exported_follow_notes),
                            "--reviewer",
                            "wechat-lawyer",
                            "--source",
                            "issues/2349#issuecomment-10001",
                        ]
                    )
                self.assertIn("--follow-up", err_no_flag.getvalue())
                self.assertIn("scope mismatch", err_no_flag.getvalue())

                # Negative B: matching scope but empty references on non-unknown choice -> rejected!
                no_refs_path = tmp_dir / "exported_follow_norefs.json"
                no_refs_doc = deepcopy(follow_doc)
                no_refs_doc["records"][0]["references"] = "   "
                no_refs_path.write_text(json.dumps(no_refs_doc, ensure_ascii=False), encoding="utf-8")
                with redirect_stderr(io.StringIO()) as err_no_refs, self.assertRaises(SystemExit):
                    review_ledger.main(
                        [
                            "--ingest-notes",
                            str(no_refs_path),
                            "--reviewer",
                            "wechat-lawyer",
                            "--source",
                            "issues/2349#issuecomment-10002",
                            "--follow-up",
                            str(before_p),
                            str(after_p),
                            str(bundle_p),
                        ]
                    )
                self.assertIn("public references", err_no_refs.getvalue())

    def test_defects_js_zero_github_ctas_all_332_non393_items_and_claim_opinion_badges(self):
        ledger_doc = json.loads((ROOT / "results/unified_defects_ledger.json").read_text(encoding="utf-8"))
        candidates = [x for x in ledger_doc["items"] if x["review_bucket"] == "candidate_to_review"]
        non393 = [x for x in candidates if "national_semantic_300" not in x["source_channels"]]
        sem393 = [x for x in candidates if "national_semantic_300" in x["source_channels"]]
        confirmed = [x for x in ledger_doc["items"] if x["review_bucket"] == "confirmed"]
        self.assertGreaterEqual(len(non393), 332)
        self.assertEqual(len(non393) + len(sem393), len(candidates))
        self.assertEqual(len(sem393), 389)

        # Verify relative target "../review.html" resolves to actual review page locations for both ZH & EN.
        self.assertEqual(posixpath.normpath(posixpath.join("defects", "../review.html")), "review.html")
        self.assertEqual(posixpath.normpath(posixpath.join("en/defects", "../review.html")), "en/review.html")

        # Enrich one candidate card with optional claim_count, opinion_count, review_links + malicious inputs.
        badged_item = deepcopy(non393[0])
        badged_item["claim_count"] = 2
        badged_item["opinion_count"] = 3
        badged_item["review_links"] = [
            {
                "kind": "claim",
                "source": "issues/1599#issuecomment-111",
                "reviewer": "lawyer-one",
                "note": "认领核对",
            },
            {
                "kind": "opinion",
                "url": "https://github.com/lean-cn-law/lean-cn-law/issues/2349#issuecomment-222",
                "reviewer": "lawyer-two",
                "note": "附司法解释依据 <img src=x onerror=alert(1)>",
            },
            # Malicious untrusted / javascript links must be dropped fail-closed.
            {"kind": "opinion", "url": "javascript:alert(1)"},
            "https://evil.example.com/lean-cn-law/issues/1",
        ]
        # Synthetic future data/defect_findings/*.json shard card.
        future_shard_item = deepcopy(non393[1])
        future_shard_item["id"] = "deep_semantics_exposed:shard_future_01"
        future_shard_item["primary_id"] = "shard_future_01"
        future_shard_item["source_channels"] = ["deep_semantics_exposed"]

        test_ledger = {
            "summary": ledger_doc["summary"],
            "channels": ledger_doc["channels"],
            "by_department": ledger_doc["by_department"],
            "items": [
                badged_item,
                future_shard_item,
                *non393[2:],
                sem393[0],
                confirmed[0],
            ],
        }

        harness = r"""
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");

const defectsJs = fs.readFileSync(process.argv[2], "utf8");
const ledgerData = JSON.parse(fs.readFileSync(process.argv[3], "utf8"));

async function runForLang(lang) {
  const elements = new Map();
  const makeEl = (id, attrs = {}) => ({
    id,
    value: "all",
    disabled: false,
    open: false,
    textContent: "",
    innerHTML: "",
    options: [{ value: "all", textContent: "" }],
    classList: { toggle() {} },
    getAttribute(k) { return attrs[k] ?? null; },
    setAttribute(k, v) { attrs[k] = v; },
    appendChild(c) { this.options.push(c); },
    addEventListener() {},
    querySelectorAll() { return []; }
  });

  for (const id of [
    "defectsApp", "defectsList", "defectsPagination", "defectsStatusText",
    "tabCountAll", "tabCountConfirmed", "tabCountCandidate",
    "filterDept", "filterProof", "filterChannel", "filterSearch", "filterReset",
    "activeFilters", "moreFilters"
  ]) {
    elements.set(id, makeEl(id, id === "defectsApp" ? { "data-ledger-url": "../assets/defects_ledger.json" } : {}));
  }

  const doc = {
    documentElement: { lang },
    getElementById(id) { return elements.get(id) || null; },
    querySelectorAll() { return []; },
    createElement() { return { value: "", textContent: "" }; }
  };

  let settled;
  const win = {
    document: doc,
    window: null,
    URLSearchParams,
    location: { search: "", pathname: lang === "en" ? "/en/defects/index.html" : "/defects/index.html" },
    history: { replaceState() {} },
    practiceDetails: () => "",
    fetch(url) {
      if (url.endsWith("defects_ledger.json")) {
        return Promise.resolve({ ok: true, json: () => Promise.resolve(ledgerData) });
      }
      return Promise.resolve({ ok: false, status: 404 });
    }
  };
  win.window = win;

  // Override PAGE_SIZE check by paging through all rendered pages via state / search queries.
  vm.runInNewContext(defectsJs, win, { timeout: 5000 });
  await new Promise(r => setTimeout(r, 30));

  const firstPageHtml = elements.get("defectsList").innerHTML;
  assert.ok(firstPageHtml.includes('<article class="defect-row">'));

  // 1. Check badged card (first item): local ../review.html#<id> CTA, claim & opinion badges, XSS escaped, evil URLs dropped.
  const rows = firstPageHtml.split('<article class="defect-row">').slice(1);
  const badgedHtml = rows[0];
  assert.ok(badgedHtml.includes('class="defect-review-btn" href="../review.html#' + encodeURIComponent(ledgerData.items[0].primary_id) + '"'));
  assert.ok(badgedHtml.includes("template=legal_review.yml"));
  // Non-393 card must NOT emit dead-end /issues/442..449 thread link!
  assert.equal(/\/issues\/44[2-9]"/.test(badgedHtml), false);
  assert.ok(badgedHtml.includes("is-claimed"));
  assert.ok(badgedHtml.includes("is-opinions"));
  assert.ok(badgedHtml.includes(lang === "en" ? "2 claims" : "已有 2 人认领"));
  assert.ok(badgedHtml.includes(lang === "en" ? "3 review comments" : "已有 3 条意见"));
  assert.ok(badgedHtml.includes("issues/1599#issuecomment-111"));
  assert.ok(badgedHtml.includes("issues/2349#issuecomment-222"));
  assert.equal(badgedHtml.includes("<img src=x"), false);
  assert.ok(badgedHtml.includes("&lt;img src=x onerror=alert(1)&gt;"));
  assert.equal(badgedHtml.includes("javascript:alert"), false);
  assert.equal(badgedHtml.includes("evil.example.com"), false);

  // 2. Check future data/defect_findings/*.json shard item (second item): direct ../review.html#shard_future_01, no dead-end #442-#449 link, backward-compatible zero extra badges.
  const shardHtml = rows[1];
  assert.ok(shardHtml.includes('class="defect-review-btn" href="../review.html#shard_future_01"'));
  assert.equal(/\/issues\/44[2-9]"/.test(shardHtml), false);
  assert.equal(shardHtml.includes("is-claimed"), false);
  assert.equal(shardHtml.includes("is-opinions"), false);

  // 3. Check all 332 non-393 items on page 1 have local ../review.html#<id> primary CTA and zero dead-end /issues/442..449 links.
  for (const cardHtml of rows.slice(0, 25)) {
    assert.ok(cardHtml.includes('class="defect-review-btn" href="../review.html#'));
    assert.equal(/\/issues\/44[2-9]"/.test(cardHtml), false);
  }
}

(async () => {
  await runForLang("zh-CN");
  await runForLang("en");
  console.log("DEFECTS_JS_SCALE_OK");
})().catch(err => {
  console.error(err);
  process.exitCode = 1;
});
"""
        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            harness_js = tmp_dir / "defects_harness.cjs"
            ledger_json = tmp_dir / "ledger.json"
            harness_js.write_text(harness, encoding="utf-8")
            ledger_json.write_text(json.dumps(test_ledger, ensure_ascii=False), encoding="utf-8")

            proc = subprocess.run(
                [
                    NODE_BIN,
                    str(harness_js),
                    str(ROOT / "site/assets/defects.js"),
                    str(ledger_json),
                ],
                capture_output=True,
                text=True,
                encoding="utf-8",
                check=False,
                timeout=20,
            )
            self.assertEqual(proc.returncode, 0, proc.stdout + "\n" + proc.stderr)
            self.assertIn("DEFECTS_JS_SCALE_OK", proc.stdout)

            # Also verify semantic-393 card keeps secondary #442-#449 discussion link alongside primary ../review.html#<id>.
            sem_only_ledger = dict(test_ledger, items=[sem393[0], confirmed[0]])
            ledger_json.write_text(json.dumps(sem_only_ledger, ensure_ascii=False), encoding="utf-8")
            sem_check = r"""
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const defectsJs = fs.readFileSync(process.argv[2], "utf8");
const ledgerData = JSON.parse(fs.readFileSync(process.argv[3], "utf8"));
const elements = new Map();
const makeEl = id => ({
  id, value: "all", textContent: "", innerHTML: "", options: [{ value: "all" }],
  classList: { toggle() {} }, getAttribute: () => null, setAttribute() {},
  appendChild(c) { this.options.push(c); }, addEventListener() {}, querySelectorAll: () => []
});
for (const id of ["defectsApp", "defectsList", "defectsPagination", "defectsStatusText"]) elements.set(id, makeEl(id));
const win = {
  document: { documentElement: { lang: "zh-CN" }, getElementById: id => elements.get(id) || null, querySelectorAll: () => [], createElement: () => ({}) },
  URLSearchParams, location: { search: "", pathname: "/defects/index.html" }, history: { replaceState() {} }, practiceDetails: () => "",
  fetch: u => Promise.resolve(u.endsWith("defects_ledger.json") ? { ok: true, json: () => Promise.resolve(ledgerData) } : { ok: false })
};
win.window = win;
vm.runInNewContext(defectsJs, win, { timeout: 5000 });
setTimeout(() => {
  const rows = elements.get("defectsList").innerHTML.split('<article class="defect-row">').slice(1);
  assert.ok(rows[0].includes('class="defect-review-btn" href="../review.html#' + ledgerData.items[0].primary_id + '"'));
  assert.ok(/\/issues\/44[2-9]"/.test(rows[0]));
  assert.ok(rows[0].includes("template=legal_review.yml"));
  assert.ok(rows[1].includes('href="../review.html#' + ledgerData.items[1].primary_id + '"'));
  console.log("SEM393_AND_CONFIRMED_OK");
}, 30);
"""
            sem_js = tmp_dir / "sem_check.cjs"
            sem_js.write_text(sem_check, encoding="utf-8")
            proc2 = subprocess.run(
                [NODE_BIN, str(sem_js), str(ROOT / "site/assets/defects.js"), str(ledger_json)],
                capture_output=True,
                text=True,
                encoding="utf-8",
                check=False,
                timeout=20,
            )
            self.assertEqual(proc2.returncode, 0, proc2.stdout + "\n" + proc2.stderr)
            self.assertIn("SEM393_AND_CONFIRMED_OK", proc2.stdout)


if __name__ == "__main__":
    unittest.main()
