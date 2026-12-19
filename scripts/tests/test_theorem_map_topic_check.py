"""Offline unit tests for incremental theorem-map mapping-binding checks (`theorem_map_build.py --check-topic`)."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import theorem_map_build as tmb  # noqa: E402


def _setup_sandbox(root: Path) -> None:
    (root / "CnLaw" / "Semantics" / "Administrative" / "OtherLaw").mkdir(parents=True, exist_ok=True)
    (root / "CnLaw" / "Semantics" / "Ecology" / "DemoLaw").mkdir(parents=True, exist_ok=True)
    (root / "docs" / "mapping" / "ecology").mkdir(parents=True, exist_ok=True)
    (root / "docs" / "en" / "mapping" / "ecology").mkdir(parents=True, exist_ok=True)
    (root / "data" / "semantic_coverage").mkdir(parents=True, exist_ok=True)

    # Pre-existing law on main with a generic short theorem name `cooperation_iff`
    (root / "CnLaw" / "Semantics" / "Administrative" / "OtherLaw" / "Basic.lean").write_text(
        "namespace CnLaw.Semantics.OtherLaw\n"
        "theorem cooperation_iff : True := trivial\n"
        "end CnLaw.Semantics.OtherLaw\n",
        encoding="utf-8",
        newline="\n",
    )
    # New topic PR Lean module whose namespace intentionally differs from its file path (like PR #2559)
    (root / "CnLaw" / "Semantics" / "Ecology" / "DemoLaw" / "Rules.lean").write_text(
        "namespace CnLaw.Semantics.DemoLaw\n"
        "theorem rule_iff : True := trivial\n"
        "theorem boundary_negated_iff : True := trivial\n"
        "end CnLaw.Semantics.DemoLaw\n",
        encoding="utf-8",
        newline="\n",
    )
    (root / "data" / "semantic_coverage" / "demo-law.json").write_text(
        json.dumps(
            [
                {
                    "law_id": "cn_07_017",
                    "article": "7",
                    "module": "CnLaw.Semantics.Ecology.DemoLaw.Rules",
                    "theorem": "CnLaw.Semantics.DemoLaw.rule_iff",
                },
                {
                    "law_id": "cn_07_017",
                    "article": "8",
                    "module": "CnLaw.Semantics.Ecology.DemoLaw.Rules",
                    "theorem": "CnLaw.Semantics.DemoLaw.boundary_negated_iff",
                },
            ],
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
        newline="\n",
    )


class TopicMappingBindingTests(unittest.TestCase):
    def test_valid_explicit_module_and_namespace_passes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _setup_sandbox(root)
            (root / "docs" / "mapping" / "ecology" / "demo-law.md").write_text(
                "# 示例法映射\n\n"
                "模块 `CnLaw.Semantics.Ecology.DemoLaw.Rules`，命名空间 `CnLaw.Semantics.DemoLaw`。\n\n"
                "| 条款 | 定理 | 说明 |\n"
                "|---|---|---|\n"
                "| 第7条 | `rule_iff` | 核验第七条全部核心要件与成立条件 |\n"
                "| 第8条 | `boundary_negated_iff` | 核验第八条否定与未定边界情形 |\n\n"
                "复验：`python scripts/verify_all.py --stage topic --base origin/main`\n",
                encoding="utf-8",
                newline="\n",
            )
            (root / "docs" / "en" / "mapping" / "ecology" / "demo-law.md").write_text(
                "# Demo Law Mapping\n\n"
                "Module `CnLaw.Semantics.Ecology.DemoLaw.Rules`, Namespace `CnLaw.Semantics.DemoLaw`.\n",
                encoding="utf-8",
                newline="\n",
            )
            errors, summary = tmb.check_topic_mapping_bindings(
                root,
                "HEAD",
                changed_paths=[
                    "CnLaw/Semantics/Ecology/DemoLaw/Rules.lean",
                    "docs/mapping/ecology/demo-law.md",
                    "docs/en/mapping/ecology/demo-law.md",
                    "data/semantic_coverage/demo-law.json",
                ],
            )
            self.assertEqual(errors, [])
            self.assertEqual(summary["bound_by_doc"]["docs/mapping/ecology/demo-law.md"], 2)

    def test_missing_scope_lead_and_cross_law_theft_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _setup_sandbox(root)
            # Mimics PR #2566: bare backticks without `模块`/`命名空间` lead keyword
            (root / "docs" / "mapping" / "ecology" / "demo-law.md").write_text(
                "# 示例法映射\n\n"
                "`CnLaw.Semantics.Ecology.DemoLaw.Rules` / `CnLaw.Semantics.DemoLaw`\n\n"
                "| 条款 | 定理 | 说明 |\n"
                "|---|---|---|\n"
                "| 第7条 | `cooperation_iff` | 跨法短名碰撞并错误覆盖了其他法律的定理 |\n",
                encoding="utf-8",
                newline="\n",
            )
            errors, _ = tmb.check_topic_mapping_bindings(
                root,
                "HEAD",
                changed_paths=[
                    "CnLaw/Semantics/Ecology/DemoLaw/Rules.lean",
                    "docs/mapping/ecology/demo-law.md",
                    "data/semantic_coverage/demo-law.json",
                ],
            )
            self.assertTrue(any("missing explicit scope declaration" in e for e in errors), errors)
            self.assertTrue(any("not bound by any Chinese mapping doc" in e for e in errors), errors)

    def test_module_path_without_actual_namespace_catches_zero_bindings(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _setup_sandbox(root)
            # Mimics PR #2559: declares file module path, omits shorter Lean namespace -> 0 bindings
            (root / "docs" / "mapping" / "ecology" / "demo-law.md").write_text(
                "# 示例法映射\n\n"
                "模块 `CnLaw.Semantics.Ecology.DemoLaw.Rules`。\n\n"
                "| 条款 | 定理 | 说明 |\n"
                "|---|---|---|\n"
                "| 第7条 | `rule_iff` | 核验第七条全部核心要件与成立条件 |\n"
                "| 第8条 | `boundary_negated_iff` | 核验第八条否定与未定边界情形 |\n",
                encoding="utf-8",
                newline="\n",
            )
            errors, summary = tmb.check_topic_mapping_bindings(
                root,
                "HEAD",
                changed_paths=[
                    "CnLaw/Semantics/Ecology/DemoLaw/Rules.lean",
                    "docs/mapping/ecology/demo-law.md",
                    "data/semantic_coverage/demo-law.json",
                ],
            )
            self.assertEqual(summary["bound_by_doc"]["docs/mapping/ecology/demo-law.md"], 0)
            self.assertTrue(any("bound 0 theorems" in e and "CnLaw.Semantics.DemoLaw" in e for e in errors), errors)

    def test_missing_base_flag_and_raw_defect_enum_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _setup_sandbox(root)
            (root / "docs" / "mapping" / "ecology" / "demo-law.md").write_text(
                "# 示例法映射\n\n"
                "模块 `CnLaw.Semantics.Ecology.DemoLaw.Rules`，命名空间 `CnLaw.Semantics.DemoLaw`。\n\n"
                "| 条款 | 定理 | 说明 |\n"
                "|---|---|---|\n"
                "| 第7条 | `rule_iff` | 属于 interpretiveGap 待补规范空白情形 |\n"
                "| 第8条 | `boundary_negated_iff` | 核验第八条否定与未定边界情形 |\n\n"
                "复验：`python scripts/verify_all.py --stage topic`\n",
                encoding="utf-8",
                newline="\n",
            )
            errors, _ = tmb.check_topic_mapping_bindings(
                root,
                "HEAD",
                changed_paths=[
                    "CnLaw/Semantics/Ecology/DemoLaw/Rules.lean",
                    "docs/mapping/ecology/demo-law.md",
                    "data/semantic_coverage/demo-law.json",
                ],
            )
            self.assertTrue(any("missing `--base origin/main`" in e for e in errors), errors)
            self.assertTrue(any("interpretiveGap" in e for e in errors), errors)


if __name__ == "__main__":
    unittest.main()
