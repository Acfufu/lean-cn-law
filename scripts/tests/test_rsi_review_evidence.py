"""Regression tests for the RSI independent audit queue."""

import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import repo_rsi_digest as rsi  # noqa: E402

HEAD = "a" * 40
OLD = "0" * 40
# Synthetic bodies based on the Markdown formats of #1710 and #1733.
AUDIT = f"""### Independent 3-Track Audit (`{HEAD}`)

- **Track 1 法源与条件** PASS　核对示例条文。
- **Track 2 工程与内核** PASS　核对示例测试。
- **Track 3 双语与链接** PASS　核对示例链接。

**VERDICT: CONVERGED**

<sub>示例署名</sub>"""
AUDIT_WITH_TABLE = AUDIT.replace("PASS　", "PASS。").replace(
    "\n- **Track 1",
    "\n| 条文 | 前提 | 结论 |\n| --- | --- | --- |\n| 示例 | 条件一 | 结论一 |\n\n- **Track 1",
    1,
).split("<sub>")[0]


class ReviewEvidenceTests(unittest.TestCase):
    def review(self, *, login="sample-reviewer", kind="User", state="COMMENTED", head=HEAD, body=AUDIT):
        return {"author": {"login": login, "__typename": kind}, "state": state,
                "commit": {"oid": head}, "body": body}

    def node(self, *reviews):
        return {
            "number": 1710, "headRefOid": HEAD, "mergeable": "MERGEABLE", "reviewDecision": None,
            "author": {"login": "sample-author"},
            "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": list(reviews)},
            "latestOpinionatedReviews": {"pageInfo": {"hasNextPage": False}, "nodes": []},
            "commits": {"nodes": [{"commit": {"oid": HEAD, "statusCheckRollup": {
                "state": "SUCCESS", "contexts": {"pageInfo": {"hasNextPage": False}, "nodes": [
                    {"name": name, "status": "COMPLETED", "conclusion": "SUCCESS"}
                    for name in ("verify", "verify-national")
                ]},
            }}}]},
        }

    def test_positive_ci_evidence_requires_exact_current_head(self):
        for oid in (OLD, None, HEAD[:8]):
            with self.subTest(oid=oid):
                node = self.node(self.review())
                node["commits"]["nodes"][0]["commit"]["oid"] = oid
                meta = rsi._review_metadata(node)
                self.assertEqual(meta["checks"], "RECHECK")
                self.assertEqual(meta["checks_detail"], "UNKNOWN")
                self.assertEqual(rsi.review_stage(meta), "Check CI")
        meta = rsi._review_metadata(self.node(self.review()))
        self.assertEqual(meta["checks"], "SUCCESS")
        self.assertEqual(rsi.review_stage(meta), "Independent audit converged")

    def test_duplicate_same_name_required_checks_block_converged_review_stage(self):
        for name in ("verify", "verify-national"):
            for extra_conclusion in ("SKIPPED", "NEUTRAL", "SUCCESS"):
                with self.subTest(name=name, extra_conclusion=extra_conclusion):
                    node = self.node(self.review())
                    nodes = node["commits"]["nodes"][0]["commit"]["statusCheckRollup"]["contexts"]["nodes"]
                    nodes.append({"name": name, "status": "COMPLETED", "conclusion": extra_conclusion})
                    meta = rsi._review_metadata(node)
                    self.assertEqual(meta["checks"], "RECHECK")
                    self.assertEqual(meta["checks_detail"], "OTHER")
                    self.assertEqual(rsi.review_stage(meta), "Check CI")

    def test_stale_action_required_or_missing_checks_not_current_fork_evidence(self):
        for mode in ("ACTION_REQUIRED", "MISSING"):
            node = self.node(self.review())
            node["isCrossRepository"] = True
            commit = node["commits"]["nodes"][0]["commit"]
            commit["oid"] = OLD
            if mode == "ACTION_REQUIRED":
                commit["statusCheckRollup"]["state"] = "ACTION_REQUIRED"
                commit["statusCheckRollup"]["contexts"]["nodes"][0]["conclusion"] = "ACTION_REQUIRED"
            else:
                commit["statusCheckRollup"] = None
            meta = rsi._review_metadata(node)
            self.assertEqual(meta["checks_detail"], "UNKNOWN")
            self.assertEqual(meta["checks"], "RECHECK")
            self.assertEqual(rsi.review_stage(meta), "Check CI")
            commit["oid"] = HEAD
            current = rsi._review_metadata(node)
            self.assertEqual(current["checks_detail"], mode)
            metrics = rsi.compute_rsi_metrics({
                "repo": "other/repo", "generated_at": "2026-12-24T07:30:00Z",
                "open_prs": [
                    {"number": 1, "draft": False, "author": "a", "labels": [], **meta},
                    {"number": 2, "draft": False, "author": "a", "labels": [], **current},
                ],
            })
            self.assertEqual(metrics.backlog_triage["external_fork_awaiting_ci"], [2])

    def test_semantics_and_proof_evidence_before_core(self):
        body = f"""### Independent PR Audit (`{HEAD}`)

**Scope**: S, K

| 编号与示例规则 | 前提与结论 | 语义核对 | 数学核对 |
|---|---|---|---|
| 1 · 达到阈值 | n ≥ 3 时触发 | 3 触发，2 不触发 | 全称等价式在 3 排除严格大于的变体 |

- **Intent**: PASS — 复核阈值是否含本数。
- **System**: PASS — 核对调用方采用相同单位。
- **Safety**: PASS — 只读核对示例。
- **S**: PASS — 应核 1 项，已核 1 项（见表 1），未核 0 项。
- **K**: PASS — 见表 1 的全称等价式及边界反例。

**VERDICT: CONVERGED**"""
        self.assertEqual(rsi._audit_details(body, HEAD), ("CONVERGED", "v2", False))
        pending = body.replace("**S**: PASS", "**S**: UNVERIFIED").replace(
            "已核 1 项（见表 1），未核 0 项", "已核 0 项，未核 1 项（原文待核）"
        )
        self.assertIsNone(rsi._audit_details(pending, HEAD)[0])

    def test_review_flows_to_digest_without_approval(self):
        node = self.node(self.review())
        graphql = {"data": {"repository": {"pullRequests": {
            "nodes": [node, dict(node, number=1711)], "pageInfo": {"hasNextPage": False},
        }}}}
        rest = [{"number": 1710, "head": {"sha": HEAD}}, {"number": 1711, "head": {"sha": OLD}}]
        with patch.object(rsi, "_gh_paginate", side_effect=[rest, [], []]), patch.object(
            rsi, "_gh_request", return_value=(graphql, {})
        ):
            snapshot = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "test-token", max_pr_file_fetches=0)
        pr = snapshot["open_prs"][0]
        self.assertTrue(pr["independent_converged_head"])
        self.assertFalse(pr["approval_seen"])
        self.assertFalse(pr["approved_head"])
        metrics = rsi.compute_rsi_metrics(snapshot)
        self.assertEqual(metrics.review_queue, {
            "Independent audit converged": [1710], "Merge state unknown": [1711],
        })
        self.assertIn("Independent audit converged (1)", rsi.render_rsi_markdown(metrics))

    def test_fullwidth_period_table_and_unsigned_verdict(self):
        for body in (
            AUDIT, AUDIT_WITH_TABLE, AUDIT_WITH_TABLE.replace("核对示例条文。", "核对 BLOCKCHAIN 条文。"),
            AUDIT.replace("**VERDICT: CONVERGED**", "__VERDICT: CONVERGED__"),
            AUDIT.replace("**VERDICT: CONVERGED**", "VERDICT: __CONVERGED__"),
        ):
            with self.subTest(body=body):
                pr = rsi._review_metadata(self.node(self.review(body=body)))
                self.assertEqual(rsi.review_stage(pr), "Independent audit converged")
                self.assertFalse(pr["approved_head"])

    def test_audit_with_skill_template_comments(self):
        body = AUDIT_WITH_TABLE.replace("PASS。", "PASS — ").replace(
            "**VERDICT: CONVERGED**", "**VERDICT: CONVERGED**   <!-- 或 VERDICT: CHANGES_REQUIRED -->",
        )
        self.assertTrue(rsi._review_metadata(self.node(self.review(body=body)))["independent_converged_head"])

    def test_rejects_non_evidence(self):
        for review in (
            self.review(login="Sample-Author"), self.review(kind="Bot"),
            dict(self.review(), author=None), dict(self.review(), commit=None),
            self.review(head=OLD), self.review(body=AUDIT.replace(HEAD, OLD)),
            self.review(body=AUDIT.replace(HEAD, HEAD[:12])),
            self.review(body="\n".join("> " + line for line in AUDIT.splitlines())),
            self.review(body="```markdown\n" + AUDIT + "\n```"),
            self.review(body=AUDIT.replace("**VERDICT: CONVERGED**", "> **VERDICT: CONVERGED**")),
            self.review(body=AUDIT.replace(" PASS", " PASS / BLOCK")),
            self.review(body=AUDIT.replace("- **Track 1", "<!--\n- **Track 1").replace(
                "**VERDICT: CONVERGED**", "-->\n**VERDICT: CONVERGED**"
            )),
            self.review(body=AUDIT.replace(" PASS", " BLOCK", 1)),
            self.review(body=AUDIT.split("**VERDICT:")[0] + "**VERDICT: CONVER"),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS。 BLOCK。", 1)),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS　／　BLOCK。", 1)),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS — CHANGES_REQUIRED。", 1)),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS — **BLOCK**。", 1)),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS — __BLOCK__。", 1)),
            self.review(body=AUDIT + "\n> 附录"),
            self.review(body=AUDIT + "\n<pre>Example</pre>"),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS — ／ BLOCK。", 1)),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS。复核仍为 FAIL。", 1)),
            self.review(body=AUDIT_WITH_TABLE.replace("PASS。", "PASS <!-- 说明 --> ／ BLOCK。", 1)),
            self.review(body=AUDIT_WITH_TABLE.replace("VERDICT: CONVERGED", "VERDICT:<!-- -->CONVERGED")),
            self.review(body=AUDIT_WITH_TABLE.replace("VERDICT: CONVERGED", "VERDICT: CON<!-- -->VERGED")),
            self.review(body=AUDIT_WITH_TABLE + "<!-- 未闭合"),
            self.review(body=AUDIT_WITH_TABLE + "```text\n未关闭"),
            self.review(body=AUDIT_WITH_TABLE + "\nVERDICT: CONVERGED"),
            self.review(body=AUDIT_WITH_TABLE.replace("- **Track 2", "```\n- **Track 2")
                        .replace("- **Track 3", "```\n- **Track 3")),
            self.review(body=AUDIT[:-2]),
            self.review(state="DISMISSED"), self.review(state="PENDING"),
        ):
            with self.subTest(review=review):
                self.assertEqual(rsi.review_stage(rsi._review_metadata(self.node(review))), "Independent review")

    def test_later_review_supersedes_or_opposes(self):
        for later in (
            self.review(state="DISMISSED"),
            self.review(body="Withdrawing my earlier verdict."),
            self.review(body=AUDIT.replace("VERDICT: CONVERGED", "VERDICT: CHANGES_REQUIRED")),
            self.review(login="another", body="**VERDICT: CHANGES_REQUIRED**"),
            self.review(login="another", body="仍需修订。\n\nVERDICT: CHANGES_REQUIRED"),
            self.review(login="another", state="CHANGES_REQUESTED"),
        ):
            with self.subTest(later=later):
                self.assertFalse(rsi._review_metadata(self.node(self.review(), later))["independent_converged_head"])
        for later in (self.review(state="PENDING"), self.review(head=OLD, state="DISMISSED")):
            with self.subTest(later=later):
                self.assertTrue(rsi._review_metadata(self.node(self.review(), later))["independent_converged_head"])

    def test_explicit_objection_survives_supplemental_comment(self):
        for body in (
            "**VERDICT: CHANGES_REQUIRED** <!-- 待作者修订 -->",
            "**VERDICT: CHANGES_REQUIRED** — unresolved finding",
            "VERDICT: CHANGES_REQUIRED <!-- 说明 --> — unresolved finding",
            "**VERDICT: CHANGES_REQUIRED — 台账有误。**",
            "VERDICT: CHANGES_REQUIRED。台账有误。",
            "**VERDICT: CHANGES_REQUIRED**。仍有实质问题",
            "<p>Context</p>\n\nVERDICT: CHANGES_REQUIRED",
            "VERDICT: CONVERGED / CHANGES_REQUIRED",
            "VERDICT: __CHANGES_REQUIRED__",
            "__VERDICT: CHANGES_REQUIRED__",
            "<pre>Example</pre>\n\nVERDICT: CHANGES_REQUIRED",
            "> 摘录\n## 修订\nVERDICT: CHANGES_REQUIRED",
        ):
            with self.subTest(body=body):
                objection = self.review(login="another", body=body)
                followup = self.review(login="another", body="补充了定位。")
                node = self.node(self.review(), objection, followup)
                self.assertFalse(rsi._review_metadata(node)["independent_converged_head"])

    def test_only_same_reviewer_full_audit_clears_objection(self):
        objection = self.review(login="another", body="VERDICT: CHANGES_REQUIRED")
        for followup in (
            self.review(login="another", body="VERDICT: CONVERGED"),
            self.review(login="another", body="- **Track 1 法源与条件**: BLOCK\n\nVERDICT: CONVERGED"),
            self.review(login="another", body=AUDIT.replace("PASS", "PASS — **BLOCK**", 1)),
            self.review(login="another", body=AUDIT + "\n> 摘录\n## 修订\nVERDICT: CHANGES_REQUIRED"),
            self.review(login="third"),
        ):
            with self.subTest(followup=followup):
                node = self.node(self.review(), objection, followup)
                self.assertFalse(rsi._review_metadata(node)["independent_converged_head"])
        node = self.node(self.review(), objection, self.review(login="another", body=AUDIT_WITH_TABLE))
        self.assertTrue(rsi._review_metadata(node)["independent_converged_head"])

    def test_incomplete_review_prevents_convergence_until_rechecked(self):
        incomplete = self.review(login="another", body="**VERDICT: CHANGES_REQUIRED** <!-- 未闭合")
        followup = self.review(login="another", body="补充了定位。")
        node = self.node(self.review(), incomplete, followup)
        self.assertFalse(rsi._review_metadata(node)["independent_converged_head"])

    def test_quoted_or_fenced_objection_is_not_a_verdict(self):
        for body in (
            "> VERDICT: CHANGES_REQUIRED", "> 示例\nVERDICT: CHANGES_REQUIRED",
            "```text <!-- 示例 -->\nVERDICT: CHANGES_REQUIRED\n```",
            "<!--\nVERDICT: CHANGES_REQUIRED\n-->", "    VERDICT: CHANGES_REQUIRED",
            "<pre>\nVERDICT: CHANGES_REQUIRED\n</pre>",
            "<code>\nVERDICT: CHANGES_REQUIRED\n</code>",
            '<PRE class="example"><code>\n__VERDICT: CHANGES_REQUIRED__\n</code></PRE>',
        ):
            with self.subTest(body=body):
                node = self.node(self.review(), self.review(login="another", body=body))
                self.assertTrue(rsi._review_metadata(node)["independent_converged_head"])

    def test_incomplete_review_data_cannot_supply_evidence(self):
        for key, flag in (("reviews", "hasPreviousPage"), ("latestOpinionatedReviews", "hasNextPage")):
            with self.subTest(connection=key):
                node = self.node(self.review())
                node[key]["pageInfo"][flag] = True
                self.assertFalse(rsi._review_metadata(node)["independent_converged_head"])

    def test_existing_queue_gates_take_precedence(self):
        pr = rsi._review_metadata(self.node(self.review()))
        for overrides, stage in (
            ({"draft": True}, "Draft"),
            ({"mergeable": "CONFLICTING"}, "Conflict"),
            ({"mergeable": "UNKNOWN"}, "Merge state unknown"),
            ({"changes_requested": True, "checks": "RECHECK"}, "Changes requested"),
            ({"checks": "RECHECK"}, "Check CI"),
            ({"labels": ["needs-owner-decision"]}, "Owner decision"),
            ({"labels": ["needs-legal-review"]}, "Legal review"),
            ({"approved_head": True}, "Recheck before merge"),
        ):
            with self.subTest(stage=stage):
                self.assertEqual(rsi.review_stage(dict(pr, **overrides)), stage)
        node = self.node(self.review())
        node["latestOpinionatedReviews"]["nodes"] = [self.review(head=OLD, state="CHANGES_REQUESTED")]
        blocked = rsi._review_metadata(node)
        self.assertFalse(blocked["independent_converged_head"])
        self.assertEqual(rsi.review_stage(blocked), "Changes requested")

    def test_v1_extra_blocking_or_unverified_item_never_converges(self):
        v1_extra_block = AUDIT.replace(
            "\n**VERDICT: CONVERGED**",
            "\n- **Intent**: BLOCK — 未覆盖原始需求。\n\n**VERDICT: CONVERGED**",
        )
        v1_extra_unverified = AUDIT.replace(
            "\n**VERDICT: CONVERGED**",
            "\n- **System**: UNVERIFIED — 尚未验证下游解析器。\n\n**VERDICT: CONVERGED**",
        )
        self.assertEqual(rsi._audit_verdict(v1_extra_block, HEAD), "CHANGES_REQUIRED")
        self.assertIsNone(rsi._audit_verdict(v1_extra_unverified, HEAD))
        # Neither can be overridden by another reviewer's PASS on the same head.
        for bad in (v1_extra_block, v1_extra_unverified):
            with self.subTest(bad=bad):
                node = self.node(self.review(login="first", body=bad), self.review(login="second", body=AUDIT))
                self.assertFalse(rsi._review_metadata(node)["independent_converged_head"])


AUDIT_V2 = f"""### Independent PR Audit (`{HEAD}`)

**Scope**: E, G

- **Intent**: PASS — 对照需求说明并独立复验正反输入通过。
- **System**: PASS — 检索下游文档、技能与解析器消费者无断裂。
- **Safety**: PASS — 全程只读，未引入越权或敏感信息。
- **E**: PASS — 新增逻辑具备 fail-closed 边界和单元测试。
- **G**: PASS — 遵循扁平共治与单一数据源边界。

**VERDICT: CONVERGED**"""

AUDIT_V2_HIGH_IMPACT = f"""### Independent PR Audit (`{HEAD}`)

**Scope**: E, G
**High-Impact**: REQUIRED

- **Intent**: PASS — 需求与验收例逐项核实通过。
- **System**: PASS — 下游调用方与测试基线均已对齐。
- **Safety**: PASS — 独立只读审查，无权限扩大。
- **E**: PASS — 边界校验和正反回归全部通过。
- **G**: PASS — 保持中文单语内部规范与零重复路由。
- **High-Impact**: PASS — 已核对在途开放 PR 路径重叠与过渡兼容性。

**Micro-RSI**
- 后续可将重复的相对链接校验下沉到公共测试辅助函数。

**VERDICT: CONVERGED**

<sub>Independent audit</sub>"""

AUDIT_V2_ZH = f"""### 独立 PR 审查（`{HEAD}`）

**审查范围**：工程与自动化、治理与协作

- **意图对齐**：通过 — 对照需求说明并独立复验正反输入通过，确认无阻塞风险。
- **全系统对齐**：通过 — 检索下游文档、技能与解析器消费者无断裂，不存在未核实项。
- **安全底线**：通过 — 全程只读，未引入越权或敏感信息。
- **工程与自动化**：通过 — 新增逻辑具备 fail-closed 边界和单元测试。
- **治理与协作**：通过 — 遵循扁平共治与单一数据源边界。

**VERDICT: CONVERGED**"""

AUDIT_V2_ZH_HIGH_IMPACT = f"""### 独立 PR 审查（`{HEAD}`）

**审查范围**：工程与自动化、治理与协作
**高影响基建**：必查

- **意图对齐**：通过 — 需求与验收例逐项核实通过。
- **全系统对齐**：通过 — 下游调用方与测试基线均已对齐。
- **安全底线**：通过 — 独立只读审查，无权限扩大。
- **工程与自动化**：通过 — 边界校验和正反回归全部通过。
- **治理与协作**：通过 — 保持直观中文标签并兼容既有历史评论。
- **高影响基建**：通过 — 已核对在途开放 PR 路径重叠与过渡兼容性，确认无阻塞风险。

**流程改进建议**
- 后续可将审查模板契约校验纳入常规文档可读性测试。

**VERDICT: CONVERGED**

<sub>独立审查</sub>"""


class ReviewEvidenceV2Tests(unittest.TestCase):
    def review(self, *, login="sample-reviewer", kind="User", state="COMMENTED", head=HEAD, body=AUDIT_V2):
        return {"author": {"login": login, "__typename": kind}, "state": state,
                "commit": {"oid": head}, "body": body}

    def node(self, *reviews):
        return {
            "number": 2300, "headRefOid": HEAD, "mergeable": "MERGEABLE", "reviewDecision": None,
            "author": {"login": "sample-author"},
            "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": list(reviews)},
            "latestOpinionatedReviews": {"pageInfo": {"hasNextPage": False}, "nodes": []},
            "commits": {"nodes": [{"commit": {"oid": HEAD, "statusCheckRollup": {
                "state": "SUCCESS", "contexts": {"pageInfo": {"hasNextPage": False}, "nodes": [
                    {"name": name, "status": "COMPLETED", "conclusion": "SUCCESS"}
                    for name in ("verify", "verify-national")
                ]},
            }}}]},
        }

    def test_v2_valid_converged_with_table_and_micro_rsi(self):
        with_table = AUDIT_V2.replace(
            "**Scope**: E, G",
            "**Scope**: S, K\n\n| 法条 | 前提 | 结论 |\n| --- | --- | --- |\n| 示例 | 条件 | 结论 |",
        ).replace("- **E**:", "- **S**:").replace("- **G**:", "- **K**:")
        for body in (
            AUDIT_V2,
            AUDIT_V2_HIGH_IMPACT,
            with_table,
            AUDIT_V2.replace("核对", "核对 BLOCKCHAIN "),
            AUDIT_V2.replace("**VERDICT: CONVERGED**", "__VERDICT: CONVERGED__"),
        ):
            with self.subTest(body=body):
                self.assertEqual(rsi._audit_verdict(body, HEAD), "CONVERGED")

        pr_ordinary = rsi._review_metadata(
            self.node(self.review(body=AUDIT_V2)),
            files=["docs/ROADMAP.md"],
            files_complete=True,
        )
        self.assertTrue(pr_ordinary["independent_converged_head"])
        self.assertEqual(pr_ordinary["high_impact_audit"], "NOT_REQUIRED")
        self.assertEqual(rsi.review_stage(pr_ordinary), "Independent audit converged")

        pr_hi = rsi._review_metadata(
            self.node(self.review(body=AUDIT_V2_HIGH_IMPACT)),
            files=[".github/workflows/ci.yml"],
            files_complete=True,
        )
        self.assertTrue(pr_hi["independent_converged_head"])
        self.assertEqual(pr_hi["high_impact_audit"], "VERIFIED")
        self.assertEqual(rsi.review_stage(pr_hi), "Independent audit converged")

    def test_v2_rejects_malformed_scope_core_tracks_rationale_and_verdict(self):
        invalid_bodies = [
            # Wrong or short SHA
            AUDIT_V2.replace(HEAD, OLD),
            AUDIT_V2.replace(HEAD, HEAD[:12]),
            # Empty, unknown, duplicate, or missing Scope
            AUDIT_V2.replace("**Scope**: E, G", "**Scope**: "),
            AUDIT_V2.replace("**Scope**: E, G", "**Scope**: E, X"),
            AUDIT_V2.replace("**Scope**: E, G", "**Scope**: E, E"),
            AUDIT_V2.replace("**Scope**: E, G\n\n", ""),
            AUDIT_V2.replace("**Scope**: E, G", "**Scope**: E, G\n**Scope**: E, G"),
            # Scope / Track set mismatch (missing G or extra S)
            AUDIT_V2.replace("- **G**: PASS — 遵循扁平共治与单一数据源边界。\n", ""),
            AUDIT_V2.replace("- **G**: PASS", "- **S**: PASS — 额外未声明。\n- **G**: PASS"),
            # Missing or duplicate Core item
            AUDIT_V2.replace("- **System**: PASS — 检索下游文档、技能与解析器消费者无断裂。\n", ""),
            AUDIT_V2.replace("- **Intent**: PASS", "- **Intent**: PASS — 重复。\n- **Intent**: PASS"),
            # High-Impact header/item mismatch or invalid N/A
            AUDIT_V2.replace("**Scope**: E, G", "**Scope**: E, G\n**High-Impact**: N/A"),
            AUDIT_V2.replace("**Scope**: E, G", "**Scope**: E, G\n**High-Impact**: REQUIRED"),
            AUDIT_V2_HIGH_IMPACT.replace("**High-Impact**: REQUIRED\n", ""),
            # Empty or punctuation-only rationale
            AUDIT_V2.replace("- **Intent**: PASS — 对照需求说明并独立复验正反输入通过。", "- **Intent**: PASS"),
            AUDIT_V2.replace("- **Intent**: PASS — 对照需求说明并独立复验正反输入通过。", "- **Intent**: PASS — ..."),
            # Non-trailing verdict or duplicate verdict
            AUDIT_V2_HIGH_IMPACT.replace("**Micro-RSI**", "**VERDICT: CONVERGED**\n\n**Micro-RSI**"),
            AUDIT_V2 + "\n\n**Micro-RSI**\n- 尾巴内容不应出现在 Verdict 之后。",
            # Audit item smuggled inside Micro-RSI
            AUDIT_V2_HIGH_IMPACT.replace(
                "- 后续可将重复的相对链接校验下沉到公共测试辅助函数。",
                "- **S**: PASS — 隐藏在 Micro-RSI 中。",
            ),
            # Quoted / fenced example in positive audit
            AUDIT_V2 + "\n```text\nexample\n```",
            AUDIT_V2 + "\n> quoted note",
            # Unknown audit key
            AUDIT_V2.replace("- **E**: PASS", "- **Extra**: PASS — 未知轨道。\n- **E**: PASS"),
        ]
        for body in invalid_bodies:
            with self.subTest(body=body):
                self.assertNotEqual(rsi._audit_verdict(body, HEAD), "CONVERGED")

    def test_successor_clearance_requires_explicit_canonical_pass_rationale(self):
        unverified = AUDIT_V2.replace(
            "- **Intent**: PASS — 对照需求说明并独立复验正反输入通过。",
            "- **Intent**: UNVERIFIED — 原 Issue 的关键验收条件待补。",
        )
        normal = "- **E**: PASS — 新增逻辑具备 fail-closed 边界和单元测试。"
        non_clearances = [
            AUDIT_V2.replace(normal, "- **E**: PASS — 本轮仅检查代码，不能执行补验核销 @a：原条件待原作者复核。"),
            AUDIT_V2.replace(normal, "- **E**: PASS — 补验核销 @a：暂不予核销，仍待原作者补充材料。"),
            AUDIT_V2.replace(normal, "- **E**: PASS — 已核测试中字符串 `补验核销 @a：示例` 被保留。"),
            AUDIT_V2.replace(normal, "- **E**: PASS — `补验核销 @a：示例写法` 仅作字符串检查。"),
            AUDIT_V2.replace(normal, "- **E**: PASS — 补验核销 @a：`示例写法`"),
            AUDIT_V2.replace(normal, "- **E**: PASS — 补验<!--hidden-->核销 @a：检查语法示例。"),
            AUDIT_V2.replace(
                "**VERDICT: CONVERGED**",
                "**非阻塞后继增强**\n- 后续讨论补验核销 @a：示例写法。\n\n**VERDICT: CONVERGED**",
            ),
            AUDIT_V2.replace(normal, "- **E**: PASS — 补验核销 @a：..."),
            AUDIT_V2.replace(normal, "- **E**: PASS — 补验核销 @a：。"),
            AUDIT_V2.replace(normal, "- **E**: PASS — 补验核销 @a：ok"),
        ]
        for body in non_clearances:
            with self.subTest(body=body):
                node = self.node(self.review(login="a", body=unverified), self.review(login="b", body=body))
                self.assertFalse(rsi._review_metadata(node, files=["docs/ROADMAP.md"], files_complete=True)["independent_converged_head"])
        clear = AUDIT_V2.replace(normal, "- **E**: PASS — 补验核销 @a：已独立重跑原缺口测试并通过。")
        node = self.node(self.review(login="a", body=unverified), self.review(login="b", body=clear))
        self.assertTrue(rsi._review_metadata(node, files=["docs/ROADMAP.md"], files_complete=True)["independent_converged_head"])

    def test_v2_block_and_unverified_precedence_and_objection_persistence(self):
        # Contradictory BLOCK with VERDICT: CONVERGED -> CHANGES_REQUIRED
        contradiction_block = AUDIT_V2.replace(
            "- **System**: PASS — 检索下游文档、技能与解析器消费者无断裂。",
            "- **System**: BLOCK — 遗漏解析器兼容。",
        )
        self.assertEqual(rsi._audit_verdict(contradiction_block, HEAD), "CHANGES_REQUIRED")

        # UNVERIFIED item -> None (incomplete/unresolved semantics)
        unverified_item = AUDIT_V2.replace(
            "- **Intent**: PASS — 对照需求说明并独立复验正反输入通过。",
            "- **Intent**: UNVERIFIED — 缺少原 Issue 验收条件。",
        )
        self.assertIsNone(rsi._audit_verdict(unverified_item, HEAD))

        # PASS / UNVERIFIED or PASS — BLOCK in rationale -> never converged
        self.assertEqual(
            rsi._audit_verdict(AUDIT_V2.replace("PASS — 对照", "PASS / BLOCK — 对照"), HEAD),
            "CHANGES_REQUIRED",
        )
        self.assertIsNone(
            rsi._audit_verdict(AUDIT_V2.replace("PASS — 对照", "PASS — UNVERIFIED 对照"), HEAD),
        )

        # Reviewer A's UNVERIFIED cannot be overridden by Reviewer B's PASS or Reviewer A's plain comment.
        for reviews in (
            (self.review(login="a", body=unverified_item), self.review(login="b", body=AUDIT_V2)),
            (self.review(login="a", body=unverified_item), self.review(login="a", body="稍后补充。")),
            (self.review(login="a", body=contradiction_block), self.review(login="b", body=AUDIT_V2)),
        ):
            with self.subTest(reviews=reviews):
                meta = rsi._review_metadata(self.node(*reviews), files=["docs/ROADMAP.md"], files_complete=True)
                self.assertFalse(meta["independent_converged_head"])

        # Only Reviewer A posting a full converged audit clears A's UNVERIFIED,
        # OR an independent successor Reviewer B explicitly writing `补验核销 @a：<实证>` in a full V2 CONVERGED audit.
        cleared = rsi._review_metadata(
            self.node(self.review(login="a", body=unverified_item), self.review(login="a", body=AUDIT_V2)),
            files=["docs/ROADMAP.md"],
            files_complete=True,
        )
        self.assertTrue(cleared["independent_converged_head"])

        successor_clear = AUDIT_V2.replace(
            "- **E**: PASS — 新增逻辑具备 fail-closed 边界和单元测试。",
            "- **E**: PASS — 补验核销 @a：已独立复核原缺口并在最新提交验证通过。",
        )
        self.assertIn("补验核销 @a", successor_clear)
        cleared_by_b = rsi._review_metadata(
            self.node(self.review(login="a", body=unverified_item), self.review(login="b", body=successor_clear)),
            files=["docs/ROADMAP.md"],
            files_complete=True,
        )
        self.assertTrue(cleared_by_b["independent_converged_head"])

        # Explicit BLOCK from Reviewer A CANNOT be cleared by Reviewer B's `补验核销 @a`.
        cannot_clear_block = rsi._review_metadata(
            self.node(self.review(login="a", body=contradiction_block), self.review(login="b", body=successor_clear)),
            files=["docs/ROADMAP.md"],
            files_complete=True,
        )
        self.assertFalse(cannot_clear_block["independent_converged_head"])

        # High-impact PR: successor B's V2 audit MUST include High-Impact to clear A's UNVERIFIED.
        hi_blocked = rsi._review_metadata(
            self.node(self.review(login="a", body=unverified_item), self.review(login="b", body=successor_clear)),
            files=[".agents/skills/lean-cn-law-pr-review/SKILL.md"],
            files_complete=True,
        )
        self.assertFalse(hi_blocked["independent_converged_head"])
        successor_hi_clear = AUDIT_V2_HIGH_IMPACT.replace(
            "- **E**: PASS — 边界校验和正反回归全部通过。",
            "- **E**: PASS — 补验核销 @a：已独立复核全部高影响路径与单测通过。",
        )
        self.assertIn("补验核销 @a", successor_hi_clear)
        hi_cleared = rsi._review_metadata(
            self.node(self.review(login="a", body=unverified_item), self.review(login="b", body=successor_hi_clear)),
            files=[".agents/skills/lean-cn-law-pr-review/SKILL.md"],
            files_complete=True,
        )
        self.assertTrue(hi_cleared["independent_converged_head"])

        # Unified Chinese advisory sections (`**非阻塞后继增强**` + `**仓库自进化建议**`) both parse cleanly,
        # while duplicate same-category evolution sections (`**仓库自进化建议**` + `**Micro-RSI**`) are rejected.
        both_advisory = AUDIT_V2.replace(
            "**VERDICT: CONVERGED**",
            "**非阻塞后继增强**\n- [后继增强] cn_08_001#86 | 接续建模撤销假释 | 新增全称定理\n\n"
            "**仓库自进化建议**\n- [基建进化] scripts/preflight_pr.py | 补齐预检 | 增补单测\n\n"
            "**VERDICT: CONVERGED**",
        )
        self.assertEqual(rsi._audit_verdict(both_advisory, HEAD), "CONVERGED")
        dup_evolution = AUDIT_V2.replace(
            "**VERDICT: CONVERGED**",
            "**仓库自进化建议**\n- [基建进化] scripts/preflight_pr.py | 补齐预检 | 增补单测\n\n"
            "**Micro-RSI**\n- 重复的自进化区块不应通过。\n\n"
            "**VERDICT: CONVERGED**",
        )
        self.assertNotEqual(rsi._audit_verdict(dup_evolution, HEAD), "CONVERGED")

    def test_v2_outer_high_impact_check_and_incomplete_file_fetch_budget(self):
        # Missing High-Impact on a high-impact path blocks convergence (even if file list is partial).
        for complete in (True, False):
            meta = rsi._review_metadata(
                self.node(self.review(body=AUDIT_V2)),
                files=[".agents/skills/lean-cn-law-pr-review/SKILL.md"],
                files_complete=complete,
            )
            self.assertFalse(meta["independent_converged_head"])
            self.assertEqual(meta["high_impact_audit"], "MISSING")
            self.assertEqual(rsi.review_stage(meta), "High-impact audit required")

        # File fetch budget truncated (max_pr_file_fetches=0) -> preserves UNKNOWN when High-Impact omitted.
        node_no_hi = self.node(self.review(body=AUDIT_V2))
        node_with_hi = self.node(self.review(body=AUDIT_V2_HIGH_IMPACT))
        node_with_hi["number"] = 2301
        graphql = {"data": {"repository": {"pullRequests": {
            "nodes": [node_no_hi, node_with_hi], "pageInfo": {"hasNextPage": False},
        }}}}
        rest = [{"number": 2300, "head": {"sha": HEAD}}, {"number": 2301, "head": {"sha": HEAD}}]
        with patch.object(rsi, "_gh_paginate", side_effect=[rest, [], []]), patch.object(
            rsi, "_gh_request", return_value=(graphql, {})
        ):
            snapshot = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "test-token", max_pr_file_fetches=0)
        by_num = {pr["number"]: pr for pr in snapshot["open_prs"]}
        self.assertFalse(by_num[2300]["files_complete"])
        self.assertFalse(by_num[2300]["independent_converged_head"])
        self.assertEqual(by_num[2300]["high_impact_audit"], "UNKNOWN")
        self.assertEqual(rsi.review_stage(by_num[2300]), "High-impact audit unknown")
        # PR 2301 explicitly verified High-Impact, so it still converges even without file fetches.
        self.assertTrue(by_num[2301]["independent_converged_head"])
        self.assertEqual(by_num[2301]["high_impact_audit"], "VERIFIED")
        self.assertEqual(rsi.review_stage(by_num[2301]), "Independent audit converged")

        # Existing queue gates (approval, checks, labels, changes_requested) still take precedence over High-Impact states.
        self.assertEqual(rsi.review_stage(dict(by_num[2300], approved_head=True)), "Recheck before merge")
        self.assertEqual(rsi.review_stage(dict(by_num[2300], checks="RECHECK")), "Check CI")
        self.assertEqual(rsi.review_stage(dict(by_num[2300], changes_requested=True)), "Changes requested")

    def test_audit_verdict_enforces_40_hex_head_and_handles_indented_variants(self):
        # Direct _audit_verdict() must reject short or non-hex head SHAs even when heading matches head.
        for bad_head in ("abcdef0", "g" * 40, "A" * 40):
            with self.subTest(bad_head=bad_head):
                v1_bad = AUDIT.replace(HEAD, bad_head)
                v2_bad = AUDIT_V2.replace(HEAD, bad_head)
                self.assertEqual(rsi._audit_verdict(v1_bad, bad_head), "")
                self.assertEqual(rsi._audit_verdict(v2_bad, bad_head), "")

        # Table-driven Markdown indentation, alternate list markers, duplicate verdicts, and list-nested hidden blocks.
        cases = [
            ("v2 indented UNVERIFIED bullet", AUDIT_V2.replace("- **E**:", "  - **E**: UNVERIFIED — 待核\n- **E**:"), None),
            ("v2 star BLOCK bullet", AUDIT_V2.replace("- **Safety**:", "* **Safety**: BLOCK — 有误\n- **Safety**:"), "CHANGES_REQUIRED"),
            ("v2 plus BLOCK bullet", AUDIT_V2.replace("- **Intent**:", "+ **Intent**: BLOCK — 未满足\n- **Intent**:"), "CHANGES_REQUIRED"),
            ("v2 indented opposite verdict", AUDIT_V2.replace("**VERDICT: CONVERGED**", "  VERDICT: CHANGES_REQUIRED\n**VERDICT: CONVERGED**"), "CHANGES_REQUIRED"),
            ("v2 indented duplicate converged verdict", AUDIT_V2.replace("**VERDICT: CONVERGED**", "  **VERDICT: CONVERGED**\n**VERDICT: CONVERGED**"), ""),
            ("v2 list-nested quote", AUDIT_V2.replace("**VERDICT: CONVERGED**", "- > quoted example\n\n**VERDICT: CONVERGED**"), ""),
            ("v2 list-nested fence", AUDIT_V2.replace("**VERDICT: CONVERGED**", "- ```text\nexample\n```\n\n**VERDICT: CONVERGED**"), ""),
            ("v2 list-continuation 4-space quote", AUDIT_V2.replace("**VERDICT: CONVERGED**", "- context\n    > note\n\n**VERDICT: CONVERGED**"), ""),
            ("v2 list-continuation 4-space tilde fence", AUDIT_V2.replace("**VERDICT: CONVERGED**", "- context\n    ~~~text\n    example\n    ~~~\n\n**VERDICT: CONVERGED**"), ""),
            ("v2 Micro-RSI list pre tag", AUDIT_V2_HIGH_IMPACT.replace("- 后续可将重复的相对链接校验下沉到公共测试辅助函数。", "- <pre>example</pre>"), ""),
            ("v2 Micro-RSI ordered code tag", AUDIT_V2_HIGH_IMPACT.replace("- 后续可将重复的相对链接校验下沉到公共测试辅助函数。", "1. <code>example</code>"), ""),
            ("v1 list pre tag", AUDIT.replace("**VERDICT: CONVERGED**", "- <pre>example</pre>\n\n**VERDICT: CONVERGED**"), ""),
            ("v1 ordered code tag", AUDIT.replace("**VERDICT: CONVERGED**", "1. <code>example</code>\n\n**VERDICT: CONVERGED**"), ""),
            ("v2 ordered list UNVERIFIED", AUDIT_V2.replace("- **E**:", "1. **E**: UNVERIFIED — 待核\n- **E**:"), None),
            ("v2 no-space colon BLOCK", AUDIT_V2.replace("- **E**:", "- **E**:BLOCK — 有误\n- **E**:"), "CHANGES_REQUIRED"),
            ("v2 quote directly above UNVERIFIED list item", f"### Independent PR Audit (`{HEAD}`)\n\n> note\n- **E**: UNVERIFIED — 待核", None),
            ("v1 indented UNVERIFIED bullet", AUDIT.replace("- **Track 1", "  - **E**: UNVERIFIED — 待核\n- **Track 1"), None),
            ("v1 star BLOCK bullet", AUDIT.replace("- **Track 1", "* **Safety**: BLOCK — 有误\n- **Track 1"), "CHANGES_REQUIRED"),
            ("v1 ordered list UNVERIFIED", AUDIT.replace("- **Track 1", "1. **E**: UNVERIFIED — 待核\n- **Track 1"), None),
            ("v1 no-space colon BLOCK", AUDIT.replace("- **Track 1", "- **E**:BLOCK — 有误\n- **Track 1"), "CHANGES_REQUIRED"),
            ("v1 indented opposite verdict", AUDIT.replace("**VERDICT: CONVERGED**", "  VERDICT: CHANGES_REQUIRED\n**VERDICT: CONVERGED**"), "CHANGES_REQUIRED"),
            ("4-space indented code block stays non-verdict", "    VERDICT: CHANGES_REQUIRED", ""),
        ]
        for label, body, expected in cases:
            with self.subTest(case=label):
                self.assertEqual(rsi._audit_verdict(body, HEAD), expected)

        # Two-reviewer queue regression: quote directly before UNVERIFIED list item without blank line
        # must remain unresolved and block convergence even when reviewer B submits a full PASS.
        quoted_unverified_a = f"### Independent PR Audit (`{HEAD}`)\n\n> note\n- **E**: UNVERIFIED — 待核"
        meta_q = rsi._review_metadata(
            self.node(self.review(login="a", body=quoted_unverified_a), self.review(login="b", body=AUDIT_V2_HIGH_IMPACT)),
            files=["docs/ROADMAP.md"],
            files_complete=True,
        )
        self.assertFalse(meta_q["independent_converged_head"])
        self.assertEqual(rsi.review_stage(meta_q), "Independent review")

    def test_per_reviewer_high_impact_clearance_and_mixed_v1_v2(self):
        unverified_a = AUDIT_V2.replace(
            "- **Intent**: PASS — 对照需求说明并独立复验正反输入通过。",
            "- **Intent**: UNVERIFIED — 尚缺证据。",
        )
        # Scenario: A raises UNVERIFIED -> B submits full High-Impact V2 -> A submits V2 omitting High-Impact.
        # Must remain unresolved for BOTH known high-impact paths AND incomplete file fetches.
        seq_missing_hi = self.node(
            self.review(login="a", body=unverified_a),
            self.review(login="b", body=AUDIT_V2_HIGH_IMPACT),
            self.review(login="a", body=AUDIT_V2),
        )
        for files, complete in (
            ([".agents/skills/lean-cn-law-pr-review/SKILL.md"], True),
            ([], False),
        ):
            with self.subTest(files=files, complete=complete):
                meta = rsi._review_metadata(seq_missing_hi, files=files, files_complete=complete)
                self.assertFalse(meta["independent_converged_head"])
                self.assertEqual(rsi.review_stage(meta), "Independent review")

        # On a known non-high-impact PR, A's ordinary V2 DOES clear A's UNVERIFIED.
        meta_non_hi = rsi._review_metadata(seq_missing_hi, files=["docs/ROADMAP.md"], files_complete=True)
        self.assertTrue(meta_non_hi["independent_converged_head"])
        self.assertEqual(rsi.review_stage(meta_non_hi), "Independent audit converged")

        # On a high-impact PR (or unknown files), A clears their objection ONLY after submitting High-Impact V2.
        seq_cleared = self.node(
            self.review(login="a", body=unverified_a),
            self.review(login="b", body=AUDIT_V2_HIGH_IMPACT),
            self.review(login="a", body=AUDIT_V2_HIGH_IMPACT),
        )
        for files, complete in (
            ([".agents/skills/lean-cn-law-pr-review/SKILL.md"], True),
            ([], False),
        ):
            with self.subTest(cleared_files=files, complete=complete):
                meta = rsi._review_metadata(seq_cleared, files=files, files_complete=complete)
                self.assertTrue(meta["independent_converged_head"])
                self.assertEqual(meta["high_impact_audit"], "VERIFIED")
                self.assertEqual(rsi.review_stage(meta), "Independent audit converged")

        # Mixed V1 + V2: A raises V1 CHANGES_REQUIRED, then A submits V2 omitting High-Impact on high-impact PR -> still blocked!
        v1_objection = AUDIT.replace("VERDICT: CONVERGED", "VERDICT: CHANGES_REQUIRED")
        mixed_blocked = self.node(
            self.review(login="a", body=v1_objection),
            self.review(login="b", body=AUDIT),
            self.review(login="a", body=AUDIT_V2),
        )
        meta_mixed_blocked = rsi._review_metadata(
            mixed_blocked, files=[".github/workflows/ci.yml"], files_complete=True
        )
        self.assertFalse(meta_mixed_blocked["independent_converged_head"])

        # V1 CANNOT downgrade/clear A's earlier V2 High-Impact/UNVERIFIED objection on high-impact or unknown-files PR.
        v2_hi_unverified = AUDIT_V2_HIGH_IMPACT.replace(
            "- **High-Impact**: PASS — 已核对在途开放 PR 路径重叠与过渡兼容性。",
            "- **High-Impact**: UNVERIFIED — 尚待核对在途 PR。",
        )
        seq_v1_downgrade = self.node(
            self.review(login="a", body=v2_hi_unverified),
            self.review(login="b", body=AUDIT_V2_HIGH_IMPACT),
            self.review(login="a", body=AUDIT),
        )
        for files, complete in (
            ([".agents/skills/lean-cn-law-pr-review/SKILL.md"], True),
            ([], False),
        ):
            with self.subTest(v1_downgrade_files=files, complete=complete):
                meta = rsi._review_metadata(seq_v1_downgrade, files=files, files_complete=complete)
                self.assertFalse(meta["independent_converged_head"])
                self.assertEqual(rsi.review_stage(meta), "Independent review")

        # Also verify end-to-end via fetch_live_snapshot for both Skills path and budget=0.
        graphql = {"data": {"repository": {"pullRequests": {"nodes": [seq_v1_downgrade], "pageInfo": {"hasNextPage": False}}}}}
        rest = [{"number": 2300, "head": {"sha": HEAD}}]
        for budget, fetched in ((1, [".agents/skills/lean-cn-law-pr-review/SKILL.md"]), (0, [])):
            with self.subTest(budget=budget, fetched=fetched):
                with patch.object(rsi, "_gh_paginate", side_effect=[rest, [], []]), patch.object(
                    rsi, "_gh_request", return_value=(graphql, {})
                ), patch.object(rsi, "fetch_pr_files", return_value=[{"filename": p} for p in fetched]):
                    snap = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "test-token", max_pr_file_fetches=budget)
                pr = snap["open_prs"][0]
                self.assertFalse(pr["independent_converged_head"])
                self.assertEqual(rsi.review_stage(pr), "Independent review")

        # Mixed V1 + V2 without objections converges cleanly.
        mixed_ok = self.node(
            self.review(login="a", body=AUDIT),
            self.review(login="b", body=AUDIT_V2),
        )
        meta_mixed_ok = rsi._review_metadata(mixed_ok, files=["docs/ROADMAP.md"], files_complete=True)
        self.assertTrue(meta_mixed_ok["independent_converged_head"])
        self.assertEqual(rsi.review_stage(meta_mixed_ok), "Independent audit converged")

    def test_file_fetch_budget_boundary_40_vs_41(self):
        # PR #40 gets its files fetched (non-high-impact -> converged); PR #41 exceeds budget -> UNKNOWN.
        pr_nums = list(range(1, 42))
        nodes = [dict(self.node(self.review(body=AUDIT_V2)), number=n) for n in pr_nums]
        graphql = {"data": {"repository": {"pullRequests": {"nodes": nodes, "pageInfo": {"hasNextPage": False}}}}}
        rest = [{"number": n, "head": {"sha": HEAD}} for n in pr_nums]
        with patch.object(rsi, "_gh_paginate", side_effect=[rest, [], []]), patch.object(
            rsi, "_gh_request", return_value=(graphql, {})
        ), patch.object(rsi, "fetch_pr_files", return_value=[{"filename": "docs/ROADMAP.md"}]):
            snapshot = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "test-token", max_pr_file_fetches=40)
        by_num = {pr["number"]: pr for pr in snapshot["open_prs"]}
        self.assertTrue(by_num[40]["files_complete"])
        self.assertTrue(by_num[40]["independent_converged_head"])
        self.assertEqual(rsi.review_stage(by_num[40]), "Independent audit converged")
        self.assertFalse(by_num[41]["files_complete"])
        self.assertFalse(by_num[41]["independent_converged_head"])
        self.assertEqual(by_num[41]["high_impact_audit"], "UNKNOWN")
        self.assertEqual(rsi.review_stage(by_num[41]), "High-impact audit unknown")

    def test_stale_cr_deadlock_detected_fail_closed_without_weakening_review_stage(self):
        stale_cr = self.review(login="old-reviewer", state="CHANGES_REQUESTED", head=OLD, body="")
        stale_cr["submittedAt"] = "2026-12-14T10:00:00Z"

        def make_node(*reviews, opinions=None, threads=None, threads_truncated=False, head_date="2026-12-15T12:00:00Z"):
            node = self.node(*reviews)
            node["latestOpinionatedReviews"]["nodes"] = list(opinions or [])
            node["reviewThreads"] = {
                "pageInfo": {"hasNextPage": threads_truncated},
                "nodes": list(threads or []),
            }
            node["commits"]["nodes"][0]["commit"]["oid"] = HEAD
            node["commits"]["nodes"][0]["commit"]["committedDate"] = head_date
            return node

        # 1. V1 converged on current HEAD + stale old-SHA CR + 0 unresolved threads -> Bucket 1, review_stage stays blocked
        node_v1 = make_node(self.review(login="r2", body=AUDIT), opinions=[stale_cr], threads=[{"isResolved": True}])
        meta_v1 = rsi._review_metadata(node_v1, files=["docs/ROADMAP.md"], files_complete=True)
        self.assertFalse(meta_v1["independent_converged_head"])
        self.assertEqual(rsi.review_stage(meta_v1), "Changes requested")
        self.assertTrue(meta_v1["stale_changes_requested_only"])
        self.assertTrue(meta_v1["current_head_audit_converged"])
        self.assertFalse(meta_v1["has_current_head_objection"])
        self.assertEqual(meta_v1["unresolved_review_threads"], 0)
        self.assertEqual(meta_v1["latest_changes_requested_at"], "2026-12-14T10:00:00Z")
        self.assertEqual(meta_v1["head_revised_at"], "2026-12-15T12:00:00Z")

        # 2. V2 converged on non-high-impact path vs missing High-Impact on high-impact path
        node_v2 = make_node(self.review(login="r2", body=AUDIT_V2), opinions=[stale_cr])
        meta_v2_ok = rsi._review_metadata(node_v2, files=["docs/ROADMAP.md"], files_complete=True)
        self.assertTrue(meta_v2_ok["current_head_audit_converged"])
        meta_v2_hi_missing = rsi._review_metadata(node_v2, files=[".github/workflows/ci.yml"], files_complete=True)
        self.assertFalse(meta_v2_hi_missing["current_head_audit_converged"])
        meta_v2_unknown_files = rsi._review_metadata(node_v2, files=[], files_complete=False)
        self.assertFalse(meta_v2_unknown_files["current_head_audit_converged"])

        # 3. Formal APPROVED on current HEAD + stale old-SHA CR -> Bucket 1
        head_approval = self.review(login="r2", state="APPROVED", head=HEAD, body="")
        node_approved = make_node(opinions=[stale_cr, head_approval])
        meta_approved = rsi._review_metadata(node_approved)
        self.assertTrue(meta_approved["approved_head"])
        self.assertTrue(meta_approved["stale_changes_requested_only"])
        self.assertFalse(meta_approved["has_current_head_objection"])

        # Verify through compute_rsi_metrics
        snap = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T12:00:00Z",
            "open_prs": [
                {"number": 1, "draft": False, "author": "a", "labels": [], **meta_v1},
                {"number": 2, "draft": False, "author": "a", "labels": [], **meta_v2_ok},
                {"number": 3, "draft": False, "author": "a", "labels": [], **meta_v2_hi_missing},
                {"number": 4, "draft": False, "author": "a", "labels": [], **meta_v2_unknown_files},
                {"number": 5, "draft": False, "author": "a", "labels": [], **meta_approved},
            ],
        }
        metrics = rsi.compute_rsi_metrics(snap)
        self.assertEqual(metrics.backlog_triage["converged_blocked_by_stale_cr"], [1, 2, 5])
        # PRs already converged/approved on HEAD must not also appear as waiting for re-review;
        # PRs 3 & 4 lack valid convergence so they still wait for re-review (>12h since 2026-12-15T12:00Z).
        self.assertEqual(metrics.backlog_triage["author_revised_waiting_rereview"], [3, 4])

        # 4. Fail-closed negative controls must NEVER enter converged_blocked_by_stale_cr
        current_head_cr = self.review(login="r3", state="CHANGES_REQUESTED", head=HEAD, body="")
        missing_sha_cr = dict(stale_cr, commit=None)
        bot_head_cr = self.review(login="ci-bot", kind="Bot", state="CHANGES_REQUESTED", head=HEAD, body="")
        head_objection = self.review(login="r3", body=AUDIT_V2.replace("- **Safety**: PASS", "- **Safety**: BLOCK"))
        neg_nodes = [
            ("CR on current HEAD", make_node(self.review(login="r2", body=AUDIT), opinions=[current_head_cr])),
            ("CR with missing commit SHA", make_node(self.review(login="r2", body=AUDIT), opinions=[missing_sha_cr])),
            ("Bot CR on current HEAD", make_node(opinions=[stale_cr, head_approval, bot_head_cr])),
            ("Current-HEAD BLOCK objection", make_node(self.review(login="r2", body=AUDIT), head_objection, opinions=[stale_cr, head_approval])),
            ("Unresolved review thread", make_node(self.review(login="r2", body=AUDIT), opinions=[stale_cr], threads=[{"isResolved": False}])),
            ("Truncated reviewThreads", make_node(self.review(login="r2", body=AUDIT), opinions=[stale_cr], threads_truncated=True)),
            ("Self-authored VERDICT: CONVERGED", make_node(self.review(login="Sample-Author", body=AUDIT), opinions=[stale_cr])),
        ]
        for key in ("review_threads_complete", "unresolved_review_threads", "has_current_head_objection"):
            with self.subTest(missing=key):
                row = dict(snap["open_prs"][0])
                row.pop(key)
                partial = rsi.compute_rsi_metrics({**snap, "open_prs": [row]})
                self.assertEqual(partial.backlog_triage["converged_blocked_by_stale_cr"], [])

        missing_time = dict(stale_cr)
        missing_time.pop("submittedAt")
        for opinion in (missing_time, dict(stale_cr, submittedAt="invalid"), dict(stale_cr, submittedAt="2026-12-14")):
            with self.subTest(cr=opinion):
                unknown = rsi._review_metadata(make_node(opinions=[stale_cr, dict(
                    opinion, author={"__typename": "User", "login": "other-reviewer"}
                )]))
                partial = rsi.compute_rsi_metrics({**snap, "open_prs": [{"number": 6, **unknown}]})
                self.assertEqual(partial.backlog_triage["author_revised_waiting_rereview"], [])
                self.assertEqual(rsi.review_stage(unknown), "Changes requested")

        neg_nodes.append(("Unknown review thread", make_node(opinions=[stale_cr, head_approval], threads=[None])))
        no_threads = make_node(opinions=[stale_cr, head_approval])
        no_threads.pop("reviewThreads")
        neg_nodes.append(("Missing reviewThreads", no_threads))

        for oid in (OLD, None):
            wrong_ci = make_node(opinions=[stale_cr, head_approval])
            wrong_ci["commits"]["nodes"][0]["commit"]["oid"] = oid
            neg_nodes.append((f"CI not bound to HEAD: {oid}", wrong_ci))

        abbreviated = dict(stale_cr, commit={"oid": HEAD[:8]})
        neg_nodes.append(("Abbreviated CR commit", make_node(opinions=[abbreviated, head_approval])))
        unknown_page = make_node(opinions=[stale_cr, head_approval])
        unknown_page["commits"]["nodes"][0]["commit"]["statusCheckRollup"]["contexts"].pop("pageInfo")
        neg_nodes.append(("Unknown CI pagination", unknown_page))

        for nodes in (None, [None]):
            incomplete = make_node(opinions=[stale_cr, head_approval])
            if nodes is None:
                incomplete["reviews"].pop("nodes")
            else:
                incomplete["reviews"]["nodes"] = nodes
            neg_nodes.append((f"Incomplete review history: {nodes}", incomplete))

        with self.subTest(case="Local date is not a revision timestamp"):
            undated = rsi._review_metadata(make_node(opinions=[stale_cr], head_date="2026-12-15"))
            self.assertNotIn("head_revised_at", undated)

        # Also test truncated latestOpinionatedReviews and truncated reviews
        trunc_op = make_node(self.review(login="r2", body=AUDIT), opinions=[stale_cr])
        trunc_op["latestOpinionatedReviews"]["pageInfo"]["hasNextPage"] = True
        neg_nodes.append(("Truncated latestOpinionatedReviews", trunc_op))
        trunc_rev = make_node(self.review(login="r2", body=AUDIT), opinions=[stale_cr, head_approval])
        trunc_rev["reviews"]["pageInfo"]["hasPreviousPage"] = True
        neg_nodes.append(("Truncated reviews", trunc_rev))

        for label, neg_node in neg_nodes:
            with self.subTest(case=label):
                meta = rsi._review_metadata(neg_node, files=["docs/ROADMAP.md"], files_complete=True)
                m = rsi.compute_rsi_metrics({
                    "repo": "other/repo",
                    "generated_at": "2026-12-16T12:00:00Z",
                    "open_prs": [{"number": 99, "draft": False, "author": "sample-author", "labels": [], **meta}],
                })
                self.assertEqual(m.backlog_triage["converged_blocked_by_stale_cr"], [])

    def test_v2_chinese_labels_converge_and_preserve_strict_contracts(self):
        all_five_zh = f"""### 独立 PR 审查 (`{HEAD}`)

**审查范围**：法律语义、Lean 内核、工程与自动化、文档与站点、治理与协作

| 法条 | 前提 | 结论 |
| --- | --- | --- |
| 示例 | 条件 | 结论 |

- **意图对齐**：通过 — 已核验需求来源与可证伪验收条件，无阻塞问题。
- **全系统对齐**：通过 — 已同步检索下游脚本、文档与测试，无未核实缺口。
- **安全底线**：通过 — 独立只读，遵守宪法与版权红线。
- **法律语义**：通过 — 应核 1 项，已核 1 项，未核 0 项。
- **Lean 内核**：通过 — 纯内核零公理扩展，边界定理覆盖完备。
- **工程与自动化**：通过 — 正反单测全绿。
- **文档与站点**：通过 — 中英双语同步且渲染正常。
- **治理与协作**：通过 — 符合读者意识与单一数据源约定。

**VERDICT: CONVERGED**"""

        for body in (
            AUDIT_V2_ZH,
            AUDIT_V2_ZH_HIGH_IMPACT,
            all_five_zh,
            AUDIT_V2_ZH.replace("工程与自动化、治理与协作", "工程与自动化，治理与协作"),
            AUDIT_V2_ZH.replace("工程与自动化、治理与协作", "工程与自动化, 治理与协作"),
            AUDIT_V2_ZH.replace("**：", "**: "),
            all_five_zh.replace("Lean 内核", "Lean内核"),
            AUDIT_V2_ZH_HIGH_IMPACT.replace("**流程改进建议**", "### 流程改进建议"),
        ):
            with self.subTest(valid_zh=body[:60]):
                self.assertEqual(rsi._audit_verdict(body, HEAD), "CONVERGED")

        # Ordinary non-high-impact vs high-impact path verification with Chinese labels
        pr_ordinary = rsi._review_metadata(
            self.node(self.review(body=AUDIT_V2_ZH)),
            files=["docs/ROADMAP.md"],
            files_complete=True,
        )
        self.assertTrue(pr_ordinary["independent_converged_head"])
        self.assertEqual(pr_ordinary["high_impact_audit"], "NOT_REQUIRED")

        pr_hi_missing = rsi._review_metadata(
            self.node(self.review(body=AUDIT_V2_ZH)),
            files=[".agents/skills/lean-cn-law-pr-review/protocol.md"],
            files_complete=True,
        )
        self.assertFalse(pr_hi_missing["independent_converged_head"])
        self.assertEqual(pr_hi_missing["high_impact_audit"], "MISSING")
        self.assertEqual(rsi.review_stage(pr_hi_missing), "High-impact audit required")

        pr_hi_ok = rsi._review_metadata(
            self.node(self.review(body=AUDIT_V2_ZH_HIGH_IMPACT)),
            files=[".agents/skills/lean-cn-law-pr-review/protocol.md"],
            files_complete=True,
        )
        self.assertTrue(pr_hi_ok["independent_converged_head"])
        self.assertEqual(pr_hi_ok["high_impact_audit"], "VERIFIED")
        self.assertEqual(rsi.review_stage(pr_hi_ok), "Independent audit converged")

        # Invalid Chinese audit contracts must NEVER converge
        invalid_zh = [
            AUDIT_V2_ZH.replace(HEAD, OLD),
            AUDIT_V2_ZH.replace(HEAD, HEAD[:12]),
            AUDIT_V2_ZH.replace("工程与自动化、治理与协作", ""),
            AUDIT_V2_ZH.replace("工程与自动化、治理与协作", "工程与自动化、"),
            AUDIT_V2_ZH.replace("工程与自动化、治理与协作", "工程与自动化、未知专项"),
            AUDIT_V2_ZH.replace("工程与自动化、治理与协作", "工程与自动化、工程与自动化"),
            # Cross-alias duplicate in Scope or bullets must be rejected
            AUDIT_V2_ZH.replace("工程与自动化、治理与协作", "工程与自动化、E"),
            AUDIT_V2_ZH.replace("- **治理与协作**：通过", "- **E**: PASS — 跨别名重复。\n- **治理与协作**：通过"),
            # Duplicate headers across Chinese and English
            AUDIT_V2_ZH.replace("**审查范围**：工程与自动化、治理与协作", "**审查范围**：工程与自动化、治理与协作\n**Scope**: E, G"),
            AUDIT_V2_ZH_HIGH_IMPACT.replace("**高影响基建**：必查", "**高影响基建**：必查\n**High-Impact**: REQUIRED"),
            # Disallowed non-omitted High-Impact values or header/item mismatch
            AUDIT_V2_ZH.replace("**审查范围**：工程与自动化、治理与协作", "**审查范围**：工程与自动化、治理与协作\n**高影响基建**：无需"),
            AUDIT_V2_ZH.replace("**审查范围**：工程与自动化、治理与协作", "**审查范围**：工程与自动化、治理与协作\n**高影响基建**：必查"),
            AUDIT_V2_ZH_HIGH_IMPACT.replace("**高影响基建**：必查\n", ""),
            # Missing or empty rationale after 通过
            AUDIT_V2_ZH.replace("- **意图对齐**：通过 — 对照需求说明并独立复验正反输入通过，确认无阻塞风险。", "- **意图对齐**：通过"),
            AUDIT_V2_ZH.replace("- **意图对齐**：通过 — 对照需求说明并独立复验正反输入通过，确认无阻塞风险。", "- **意图对齐**：通过 — ..."),
            # Trailing or duplicated 流程改进建议 / smuggled audit item
            AUDIT_V2_ZH_HIGH_IMPACT.replace("**流程改进建议**", "**VERDICT: CONVERGED**\n\n**流程改进建议**"),
            AUDIT_V2_ZH_HIGH_IMPACT.replace("**流程改进建议**", "**流程改进建议**\n- 项一。\n\n**Micro-RSI**"),
            AUDIT_V2_ZH_HIGH_IMPACT.replace(
                "- 后续可将审查模板契约校验纳入常规文档可读性测试。",
                "- **法律语义**：通过 — 隐藏在流程改进建议中。",
            ),
            # Word starting with 通过 without delimiter must fail
            AUDIT_V2_ZH.replace("通过 — 对照", "通过测试但未完成"),
        ]
        for body in invalid_zh:
            with self.subTest(invalid_zh=body):
                self.assertNotEqual(rsi._audit_verdict(body, HEAD), "CONVERGED")

        # Fail-closed BLOCK (阻塞) and UNVERIFIED (未核实) semantics in Chinese
        zh_block = AUDIT_V2_ZH.replace(
            "- **全系统对齐**：通过 — 检索下游文档、技能与解析器消费者无断裂，不存在未核实项。",
            "- **全系统对齐**：阻塞 — 遗漏解析器兼容。",
        )
        self.assertEqual(rsi._audit_verdict(zh_block, HEAD), "CHANGES_REQUIRED")

        zh_unverified = AUDIT_V2_ZH.replace(
            "- **意图对齐**：通过 — 对照需求说明并独立复验正反输入通过，确认无阻塞风险。",
            "- **意图对齐**：未核实 — 缺少原 Issue 验收条件。",
        )
        self.assertIsNone(rsi._audit_verdict(zh_unverified, HEAD))

        self.assertEqual(
            rsi._audit_verdict(AUDIT_V2_ZH.replace("通过 — 对照", "通过 / 阻塞 — 对照"), HEAD),
            "CHANGES_REQUIRED",
        )
        self.assertIsNone(
            rsi._audit_verdict(AUDIT_V2_ZH.replace("通过 — 对照", "通过 | 未核实 — 对照"), HEAD),
        )
        self.assertEqual(
            rsi._audit_verdict(
                AUDIT_V2_ZH_HIGH_IMPACT.replace(
                    "- 后续可将审查模板契约校验纳入常规文档可读性测试。",
                    "- **法律语义**：阻塞 — 隐藏在流程改进建议中的阻塞项。",
                ),
                HEAD,
            ),
            "CHANGES_REQUIRED",
        )
        self.assertIsNone(
            rsi._audit_verdict(
                AUDIT_V2_ZH.replace("- **工程与自动化**：", "  - **工程与自动化**：未核实 — 待核\n- **工程与自动化**："),
                HEAD,
            ),
        )
        self.assertEqual(
            rsi._audit_verdict(
                AUDIT_V2_ZH.replace("- **安全底线**：", "* **安全底线**：阻塞 — 越权改动\n- **安全底线**："),
                HEAD,
            ),
            "CHANGES_REQUIRED",
        )

        # Reviewer A's Chinese 未核实 cannot be cleared by Reviewer B's legacy or Chinese PASS;
        # only Reviewer A posting a full converged audit (including 高影响基建 on high-impact paths) clears it.
        blocked_by_a = self.node(
            self.review(login="a", body=zh_unverified),
            self.review(login="b", body=AUDIT_V2_HIGH_IMPACT),
        )
        self.assertFalse(
            rsi._review_metadata(blocked_by_a, files=["docs/ROADMAP.md"], files_complete=True)["independent_converged_head"]
        )
        cleared_by_a_hi = self.node(
            self.review(login="a", body=zh_unverified),
            self.review(login="b", body=AUDIT_V2_HIGH_IMPACT),
            self.review(login="a", body=AUDIT_V2_ZH_HIGH_IMPACT),
        )
        meta_cleared = rsi._review_metadata(
            cleared_by_a_hi,
            files=[".agents/skills/lean-cn-law-pr-review/protocol.md"],
            files_complete=True,
        )
        self.assertTrue(meta_cleared["independent_converged_head"])
        self.assertEqual(meta_cleared["high_impact_audit"], "VERIFIED")

    def test_chinese_objections_remain_visible_across_punctuation(self):
        key = "- **高影响基建**："
        original = next(line for line in AUDIT_V2_ZH_HIGH_IMPACT.splitlines() if line.startswith(key))
        for status, expected in (
            ("通过（阻塞！请修正）", "CHANGES_REQUIRED"),
            ("通过 — 未核实、阻塞！", "CHANGES_REQUIRED"),
            ("通过 — **阻塞**? 必须复核", "CHANGES_REQUIRED"),
            ("通过 — 『未核实』", None),
            ("通过 — *阻塞*！请修正", "CHANGES_REQUIRED"),
            ("通过 — _未核实_！缺原文", None),
            ("通过 — ***未核实***、__阻塞__！", "CHANGES_REQUIRED"),
            ("通过 — **_阻塞_**！请修正", "CHANGES_REQUIRED"),
            ("通过 — __*未核实*__！缺原文", None),
            ("通过 — _**未核实**_", None),
            ("通过 — 无**_阻塞_**风险。", "CONVERGED"),
            ("通过 — 不存在__*未核实*__项。", "CONVERGED"),
            ("通过 — 无*阻塞*风险。", "CONVERGED"),
            ("通过 — 未核实！请补证", None),
            ("通过 — 无阻塞风险，已排除未核实项。", "CONVERGED"),
            ("通过 — 无**阻塞**风险。", "CONVERGED"),
        ):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, key + status)
            with self.subTest(status=status):
                self.assertEqual(rsi._audit_verdict(body, HEAD), expected)
                for order in ((body, AUDIT_V2_ZH_HIGH_IMPACT), (AUDIT_V2_ZH_HIGH_IMPACT, body)):
                    meta = rsi._review_metadata(
                        self.node(*(self.review(login=str(i), body=text) for i, text in enumerate(order))),
                        files=[".agents/skills/lean-cn-law-pr-review/protocol.md"],
                        files_complete=True,
                    )
                    self.assertEqual(meta["independent_converged_head"], expected == "CONVERGED")

    def test_advisory_objections_with_noncanonical_label_separators(self):
        original = "- 后续可将审查模板契约校验纳入常规文档可读性测试。"
        for bullet, expected in (
            ("- **回归检查**　阻塞！缺原文", "CHANGES_REQUIRED"),
            ("- **回归检查**（阻塞！缺原文）", "CHANGES_REQUIRED"),
            ("1. **回归检查**　未核实！缺证据", None),
            ("* **回归检查**(__*未核实*__)", None),
            ("- 建议**后续**补充测试。", "CONVERGED"),
        ):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, bullet)
            with self.subTest(bullet=bullet):
                self.assertEqual(rsi._audit_verdict(body, HEAD), expected)
                for order in ((body, AUDIT_V2_ZH_HIGH_IMPACT), (AUDIT_V2_ZH_HIGH_IMPACT, body)):
                    meta = rsi._review_metadata(
                        self.node(*(self.review(login=str(i), body=text) for i, text in enumerate(order))),
                        files=[".agents/skills/lean-cn-law-pr-review/protocol.md"],
                        files_complete=True,
                    )
                    self.assertEqual(meta["independent_converged_head"], expected == "CONVERGED")

    def test_bold_key_suffix_is_scanned_independently_of_separator(self):
        original = "- 后续可将审查模板契约校验纳入常规文档可读性测试。"
        for marker, suffix, expected in (
            ("-", "——阻塞！缺原文", "CHANGES_REQUIRED"),
            ("1.", "【阻塞】请补回归", "CHANGES_REQUIRED"),
            ("+", "【未核实】缺原文", None),
            ("*", "→「**未核实**」", None),
            ("2)", "…UNVERIFIED / BLOCK", "CHANGES_REQUIRED"),
            ("-", "建议后续完善。", "CONVERGED"),
        ):
            bullet = f"{marker} **证据**{suffix}"
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, bullet)
            with self.subTest(bullet=bullet):
                self.assertEqual(rsi._audit_verdict(body, HEAD), expected)
                for order in ((body, AUDIT_V2_ZH_HIGH_IMPACT), (AUDIT_V2_ZH_HIGH_IMPACT, body)):
                    meta = rsi._review_metadata(
                        self.node(*(self.review(login=str(i), body=text) for i, text in enumerate(order))),
                        files=[".agents/skills/lean-cn-law-pr-review/protocol.md"],
                        files_complete=True,
                    )
                    self.assertEqual(meta["independent_converged_head"], expected == "CONVERGED")
                    self.assertEqual(meta["has_current_head_objection"], expected != "CONVERGED")

        # Noncanonical separators cannot provide positive evidence.
        for value in ("【通过】已确认", "——PASS — verified"):
            text = AUDIT_V2_ZH_HIGH_IMPACT.replace("**高影响基建**：通过", "**高影响基建**" + value)
            self.assertNotEqual(rsi._audit_verdict(text, HEAD), "CONVERGED")

    def test_chinese_denials_apply_to_a_single_status_across_emphasis(self):
        key = "- **高影响基建**："
        original = next(line for line in AUDIT_V2_ZH_HIGH_IMPACT.splitlines() if line.startswith(key))
        for gap in ("", " ", "　"):
            for sentence, expected in (
                ("已确认无{0}**阻塞**{0}风险。", "CONVERGED"),
                ("不存在{0}__*未核实*__{0}项。", "CONVERGED"),
                ("存在{0}**阻塞**{0}风险。", "CHANGES_REQUIRED"),
                ("仍有{0}_未核实_{0}事项。", None),
                ("并非无{0}**阻塞**{0}风险。", "CHANGES_REQUIRED"),
                ("无{0}*阻塞*{0}风险，但 **未核实**！", None),
                ("无{0}**阻塞**{0}风险。另项：**阻塞**！", "CHANGES_REQUIRED"),
                ("本次未发现{0}**阻塞**{0}风险。", "CONVERGED"),
                ("本次不存在{0}**未核实**{0}项。", "CONVERGED"),
                ("当前无{0}**阻塞**{0}风险。", "CONVERGED"),
                ("仅有非{0}**阻塞**{0}建议。", "CONVERGED"),
                ("并非{0}无{0}**阻塞**{0}风险。", "CHANGES_REQUIRED"),
                ("尚不能{0}确认无{0}**阻塞**{0}风险。", "CHANGES_REQUIRED"),
                ("无。{0}**阻塞**！", "CHANGES_REQUIRED"),
                ("无法确认无{0}**阻塞**{0}风险。", "CHANGES_REQUIRED"),
                ("没有{0}***未核实***{0}项。", "CONVERGED"),
            ):
                value = key + "通过 — " + sentence.format(gap)
                with self.subTest(value=value):
                    body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, value)
                    self.assertEqual(rsi._audit_verdict(body, HEAD), expected)

    def test_advisory_key_emphasis_does_not_change_objections(self):
        original = "- 后续可将审查模板契约校验纳入常规文档可读性测试。"
        for label in ("**回归检查**", "__回归检查__", "__source_check__"):
            for status, expected in (
                ("：阻塞！缺原文", "CHANGES_REQUIRED"),
                ("【未核实】缺原文", None),
                (": BLOCK — missing source", "CHANGES_REQUIRED"),
                ("——UNVERIFIED — missing source", None),
                ("【通过】已核对", ""),
            ):
                with self.subTest(label=label, status=status):
                    body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, "- " + label + status)
                    self.assertEqual(rsi._audit_verdict(body, HEAD), expected)
                    if expected != "":
                        self.assert_objection_in_both_orders(body)
        for label in ("__高影响基建__", "**高影响基建__"):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace("- **高影响基建**：", "- " + label + "：")
            self.assertNotEqual(rsi._audit_verdict(body, HEAD), "CONVERGED")

    def assert_objection_in_both_orders(self, body):
        for order in ((body, AUDIT_V2_ZH_HIGH_IMPACT), (AUDIT_V2_ZH_HIGH_IMPACT, body)):
            meta = rsi._review_metadata(
                self.node(*(self.review(login=str(i), body=text) for i, text in enumerate(order))),
                files=[".agents/skills/lean-cn-law-pr-review/protocol.md"],
                files_complete=True,
            )
            self.assertFalse(meta["independent_converged_head"])
            self.assertTrue(meta["has_current_head_objection"])
            self.assertNotEqual(meta.get("high_impact_audit"), "VERIFIED")

    def test_uncertainty_scope_does_not_depend_on_the_verification_verb(self):
        key = "- **高影响基建**："
        original = next(line for line in AUDIT_V2_ZH_HIGH_IMPACT.splitlines() if line.startswith(key))
        for phrase in (
            "无法证实无", "尚未证实不存在", "未能证实没有", "不能据此推断不存在", "难以独立断定无",
            "未能从 ci.yml 判断无", "无法根据本轮结果（含复核）证明无",
        ):
            for token in ("**阻塞**", "__未核实__"):
                with self.subTest(phrase=phrase, token=token):
                    line = key + f"通过 — {phrase} {token} 风险。"
                    body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, line)
                    self.assert_objection_in_both_orders(body)
                    expected = "CHANGES_REQUIRED" if token == "**阻塞**" else None
                    self.assertEqual(rsi._audit_verdict(body, HEAD), expected)
        for claim in ("“无 **阻塞** 风险”", "「不存在 __未核实__ 项」"):
            for verb in ("未证实", "无法确认"):
                with self.subTest(claim=claim, verb=verb):
                    line = key + f"通过 — {verb}{claim}。"
                    self.assert_objection_in_both_orders(AUDIT_V2_ZH_HIGH_IMPACT.replace(original, line))
            line = key + f"通过 — 已确认{claim}。"
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, line)
            self.assertEqual(rsi._audit_verdict(body, HEAD), "CONVERGED")
        for phrase in (
            "曾无法核对原数据. 现已证实无", "早前无法判断；当前已确认无",
            "已证实无", "可以据此推断不存在", "先前无法核实，现已确认无", "此前未通过。复核后不存在",
            "逐项核对疑点后确认无", "已确认不同平台均无", "已核对未成年人条款且确认无",
        ):
            line = key + f"通过 — {phrase} **阻塞** 风险。"
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, line)
            self.assertEqual(rsi._audit_verdict(body, HEAD), "CONVERGED")

    def test_wrapped_objections_survive_both_review_orders(self):
        suggestion = "- 后续可将审查模板契约校验纳入常规文档可读性测试。"
        for label in ("**回归检查**", "__回归检查__"):
            for wrap in ("\n  ", "  \n  "):
                for status, expected in (
                    ("阻塞！缺回放", "CHANGES_REQUIRED"), ("未核实（缺原文）", None),
                    ("BLOCK — missing replay", "CHANGES_REQUIRED"), ("UNVERIFIED — missing source", None),
                ):
                    item = f"- {label}：{wrap}{status}"
                    with self.subTest(item=item):
                        body = AUDIT_V2_ZH_HIGH_IMPACT.replace(suggestion, item)
                        self.assertEqual(rsi._audit_details(body, HEAD), (expected, "v2", False))
                        self.assert_objection_in_both_orders(body)
                        legacy = AUDIT.replace("**VERDICT:", item + "\n\n**VERDICT:")
                        self.assertEqual(rsi._audit_verdict(legacy, HEAD), expected)

    def test_continuations_only_extend_the_objection_scan(self):
        key = "- **高影响基建**："
        original = next(line for line in AUDIT_V2_ZH_HIGH_IMPACT.splitlines() if line.startswith(key))
        for value, expected in (
            ("通过 — 已核对。\n  另有风险：\n  **未核实**！", None),
            ("通过 — 已核对。\nBLOCK — missing replay", "CHANGES_REQUIRED"),
            ("通过 — 已确认无\n  **阻塞**风险。", "CONVERGED"),
            ("通过 — 无法确认无\n  **阻塞**风险。", "CHANGES_REQUIRED"),
            ("通过 — 已核对。\n\n  阻塞！缺回放", "CHANGES_REQUIRED"),
            ("通过\n  已核对。", ""),
            ("\n  通过 — 已核对。", ""),
        ):
            with self.subTest(value=value):
                body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, key + value)
                self.assertEqual(rsi._audit_verdict(body, HEAD), expected)

        for suffix in (
            "\n- 示例 BLOCK", "\n  1) 示例 UNVERIFIED", "\n### 示例 BLOCK", "\n| BLOCK | 示例 |",
            "\n\n示例 BLOCK", "\n\n      BLOCK", "\n  <!-- BLOCK -->",
            "\n  > BLOCK", "\n  ~~~\n  BLOCK\n  ~~~", "\n    <pre>UNVERIFIED</pre>",
        ):
            with self.subTest(suffix=suffix):
                body = AUDIT_V2_ZH_HIGH_IMPACT.replace(original, original + suffix)
                self.assertIn(rsi._audit_verdict(body, HEAD), ("", "CONVERGED"))

    def test_visible_autolink_and_indented_code_are_distinct(self):
        suggestion = "- 后续可将审查模板契约校验纳入常规文档可读性测试。"
        item = "- **回归检查**：\n  <https://example.org/replay> BLOCK — missing replay"
        nested = "      - **回归检查**：\n        BLOCK"
        for value in (item, "- 外层\n  - 内层\n\n" + nested):
            with self.subTest(value=value):
                body = AUDIT_V2_ZH_HIGH_IMPACT.replace(suggestion, value)
                self.assertEqual(rsi._audit_verdict(body, HEAD), "CHANGES_REQUIRED")
                self.assert_objection_in_both_orders(body)
        for prefix in ("- 示例\n\n", "- 示例\n\n      text\n"):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(suggestion, prefix + nested)
            self.assertEqual(rsi._audit_verdict(body, HEAD), "")

    def test_lazy_continuations_keep_their_parent_indent(self):
        suggestion = "- 后续可将审查模板契约校验纳入常规文档可读性测试。"
        for parent, indent in (("- 外层", ""), ("- 外层\n  - 内层", "  ")):
            for gap, expected in (("\n", "CHANGES_REQUIRED"), ("\n\n", "")):
                item = f"{parent}{gap}{indent}补充说明\n\n{indent}    - **回归检查**：BLOCK"
                with self.subTest(item=item):
                    body = AUDIT_V2_ZH_HIGH_IMPACT.replace(suggestion, item)
                    self.assertEqual(rsi._audit_verdict(body, HEAD), expected)

    def test_chinese_status_tokens_and_micro_objections_fail_closed(self):
        hi_line = "- **高影响基建**：通过 — 已核对在途开放 PR 路径重叠与过渡兼容性，确认无阻塞风险。"
        hi_files = [".agents/skills/lean-cn-law-pr-review/protocol.md"]
        ordinary_files = ["docs/ROADMAP.md"]

        # Explicit Chinese status words (including bracketed forms) must behave like
        # their em-dash / English counterparts on the single-parse layer.
        for status, expected in (
            ("未核实（缺原文）", None),
            ("未核实(缺原文)", None),
            ("阻塞（缺原文）", "CHANGES_REQUIRED"),
            ("通过 — 未核实", None),
            ("通过，阻塞", "CHANGES_REQUIRED"),
            ("通过 — 未核实（缺原文）", None),
            ("通过 — UNVERIFIED", None),
        ):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(hi_line, "- **高影响基建**：" + status)
            with self.subTest(status=status):
                self.assertEqual(rsi._audit_details(body, HEAD), (expected, "v2", False))
                self.assertEqual(rsi._audit_verdict(body, HEAD), expected)

        # Ordinary negated Chinese prose in a PASS rationale still converges.
        for status in (
            "通过 — 已核实，无阻塞风险",
            "通过 — 已核实，不存在未核实项",
            "通过 — 已核实，无未核实缺口",
        ):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(hi_line, "- **高影响基建**：" + status)
            with self.subTest(status=status):
                self.assertEqual(rsi._audit_details(body, HEAD), ("CONVERGED", "v2", True))

        # Whole-PR aggregation: another reviewer's full pass cannot clear these objections.
        for status in ("未核实 — 缺原文", "未核实（缺原文）", "通过 — 未核实"):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(hi_line, "- **高影响基建**：" + status)
            with self.subTest(status=status):
                meta = rsi._review_metadata(
                    self.node(
                        self.review(login="first", body=body),
                        self.review(login="second", body=AUDIT_V2_ZH_HIGH_IMPACT),
                    ),
                    files=hi_files,
                    files_complete=True,
                )
                self.assertFalse(meta["independent_converged_head"])
                self.assertNotEqual(meta.get("high_impact_audit"), "VERIFIED")

        blocked = AUDIT_V2_ZH_HIGH_IMPACT.replace(hi_line, "- **高影响基建**：通过，阻塞")
        meta_block = rsi._review_metadata(
            self.node(
                self.review(login="first", body=blocked),
                self.review(login="second", body=AUDIT_V2_ZH_HIGH_IMPACT),
            ),
            files=hi_files,
            files_complete=True,
        )
        self.assertFalse(meta_block["independent_converged_head"])
        self.assertNotEqual(rsi.review_stage(meta_block), "Independent audit converged")

        # Only the same reviewer posting a full converged audit clears the objection.
        blocked_bracket = AUDIT_V2_ZH_HIGH_IMPACT.replace(hi_line, "- **高影响基建**：未核实（缺原文）")
        cleared = rsi._review_metadata(
            self.node(
                self.review(login="first", body=blocked_bracket),
                self.review(login="second", body=AUDIT_V2_ZH_HIGH_IMPACT),
                self.review(login="first", body=AUDIT_V2_ZH_HIGH_IMPACT),
            ),
            files=hi_files,
            files_complete=True,
        )
        self.assertTrue(cleared["independent_converged_head"])
        self.assertEqual(cleared["high_impact_audit"], "VERIFIED")

        # Mixed-format micro suggestions carrying explicit status words must not converge;
        # plain advisory suggestions keep converging.
        for word, expected in (("BLOCK", "CHANGES_REQUIRED"), ("UNVERIFIED", None), ("PASS", "")):
            body = AUDIT_V2.replace(
                "\n**VERDICT: CONVERGED**",
                f"\n**流程改进建议**\n- **回归检查**: {word} — 入口遗漏。\n\n**VERDICT: CONVERGED**",
            )
            with self.subTest(word=word):
                self.assertEqual(rsi._audit_details(body, HEAD), (expected, "v2", False))
                meta = rsi._review_metadata(
                    self.node(self.review(login="reviewer", body=body)),
                    files=ordinary_files,
                    files_complete=True,
                )
                self.assertFalse(meta["independent_converged_head"])

        for status, expected in (("未核实 — 缺原文", None), ("阻塞（缺原文）", "CHANGES_REQUIRED")):
            body = AUDIT_V2_ZH_HIGH_IMPACT.replace(
                "- 后续可将审查模板契约校验纳入常规文档可读性测试。",
                f"- **回归检查**：{status}",
            )
            with self.subTest(status=status):
                self.assertEqual(rsi._audit_details(body, HEAD), (expected, "v2", False))

        plain = AUDIT_V2.replace(
            "\n**VERDICT: CONVERGED**",
            "\n**流程改进建议**\n- 后续可补充回归测试。\n\n**VERDICT: CONVERGED**",
        )
        self.assertEqual(rsi._audit_details(plain, HEAD), ("CONVERGED", "v2", False))
        plain_meta = rsi._review_metadata(
            self.node(self.review(login="reviewer", body=plain)),
            files=ordinary_files,
            files_complete=True,
        )
        self.assertTrue(plain_meta["independent_converged_head"])
