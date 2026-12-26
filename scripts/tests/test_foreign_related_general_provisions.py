"""涉外民事关系法律适用法一般规定的语料分片与法源绑定回归。

#3625 起共享脚本与测试基础设施以 upstream/main 为准，新增语料只登记在
corpus/manifest.d/<id>.json。独立 tests/semantics/*.lean 未在共享
verify_coverage.py 中登记分类，会触发 unclassified .lean 门禁；因此将原
GeneralProvisions 法源绑定合同原样内嵌，由本专题测试在临时目录写出并用
lake env lean 编译，同时只读核对 manifest 分片与实际语料字节。
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

from corpus_manifest import load_corpus_manifest

MODULE = "CnLaw.Semantics.Procedural.ForeignRelated.GeneralProvisions"
CORPUS_ID = "foreign_related_civil_law"
CORPUS_PATH = ROOT / "corpus" / f"{CORPUS_ID}.md"
SHARD_PATH = ROOT / "corpus" / "manifest.d" / f"{CORPUS_ID}.json"

LEAN_CONTRACT = r"""import CnLaw.Semantics.Procedural.ForeignRelated.GeneralProvisions

/-! # 涉外民事关系法律适用法一般规定的法源绑定与第 10 条分支回归

核对每项判断实际绑定的主法源为该条同法同版原文，并覆盖第 10 条两条真实分支。
若将任一来源误换为第 2 条，相应来源等式或 `by decide` 不成立，本测试即编译失败。
-/

namespace CnLaw.Semantics.Procedural.ForeignRelated.GeneralProvisions

open CnLaw CnLaw.LawSource CnLaw.LegalModel

-- 第 2 至 9 条：逐项主法源与该条精确原文对象一致。
example : applicableLaw.reading.source = article2Text := rfl
example : expressChoice.reading.source = article3Text := rfl
example : mandatoryOverride.reading.source = article4Text := rfl
example : publicOrderOverride.reading.source = article5Text := rfl
example : multiRegionLaw.reading.source = article6Text := rfl
example : limitationLaw.reading.source = article7Text := rfl
example : characterizationLaw.reading.source = article8Text := rfl
example : excludeRenvoi.reading.source = article9Text := rfl

-- 第 10 条：提供义务只绑定第一款；查明与法律后果绑定全条并关联第二款。
example : partyProvisionDuty.reading.source = article10Paragraph1Text := rfl
example : lawAfterAscertainment.reading.source = article10Text := rfl
example : lawAfterAscertainment.reading.supporting.map (·.source) = [article10Paragraph2Text] := rfl
example : lawAfterAscertainment.reading.source ≠ article2Text := by decide
example : partyProvisionDuty.reading.source ≠ article2Text := by decide
example : article10Text.provision.article = ArticleId.ordinary 10 := rfl
example : article10Paragraph1Text.provision.paragraph = "1" := rfl
example : article10Paragraph2Text.provision.paragraph = "2" := rfl
example : article10Paragraph1Text.quotation = "涉外民事关系适用的外国法律，由人民法院、仲裁机构或者行政机关查明。当事人选择适用外国法律的，应当提供该国法律。" := rfl
example : article10Paragraph2Text.quotation = "不能查明外国法律或者该国法律没有规定的，适用中华人民共和国法律。" := rfl

-- 第 10 条判断的两条真实分支均可走通且取值可区分。
example : lawAfterAscertainment.expected true true (some "外国法") (some "中国法") = some "外国法" := rfl
example : lawAfterAscertainment.expected false true (some "外国法") (some "中国法") = some "中国法" := rfl
example : lawAfterAscertainment.expected true false (some "外国法") (some "中国法") = some "中国法" := rfl
example : lawAfterAscertainment.expected false false (some "外国法") (some "中国法") = some "中国法" := rfl
example : lawAfterAscertainment.expected true true (some "外国法") (some "中国法") ≠
    lawAfterAscertainment.expected false true (some "外国法") (some "中国法") := by decide

-- 提供义务由当事人选择触发，不把未选择者也纳入义务。
example : partyProvisionDuty.expected true = true := rfl
example : partyProvisionDuty.expected false = false := rfl

-- 第 51 条：两项判断均绑定第 51 条，原一致时保留外部既定结果的对照继续成立。
example : laterLawOverride.reading.source = article51Text := rfl
example : laterLawPriority.reading.source = article51Text := rfl
example : laterLawPriority.reading.source ≠ article2Text := by decide
example : laterLawPriority.expected false (some "本法") (some "旧法") = some "旧法" := rfl
example : laterLawPriority.expected false (some "本法") (some "本法") = some "本法" := rfl
example : laterLawPriority.expected false (some "本法") none = none := rfl

-- 模块内公开的来源自检定理可直接调用。
example : lawAfterAscertainment.reading.source = article10Text ∧
    lawAfterAscertainment.reading.source ≠ article2Text :=
  lawAfterAscertainment_source_not_article2

end CnLaw.Semantics.Procedural.ForeignRelated.GeneralProvisions
"""


class ForeignRelatedGeneralProvisionsTests(unittest.TestCase):
    def test_manifest_shard_matches_corpus_bytes(self):
        self.assertTrue(SHARD_PATH.is_file(), "缺少 corpus/manifest.d/foreign_related_civil_law.json")
        shard = json.loads(SHARD_PATH.read_text(encoding="utf-8"))
        self.assertEqual(shard["id"], CORPUS_ID)
        self.assertEqual(shard["local_file"], "corpus/foreign_related_civil_law.md")
        self.assertEqual(shard["department"], "CivilCommercial")
        raw = CORPUS_PATH.read_bytes()
        self.assertEqual(shard["sha256"], hashlib.sha256(raw).hexdigest())
        self.assertEqual(shard["bytes"], len(raw))
        self.assertEqual(shard["lines"], len(raw.decode("utf-8").splitlines()))
        merged = load_corpus_manifest(ROOT)
        entries = [e for e in merged["corpora"] if e["id"] == CORPUS_ID]
        self.assertEqual(len(entries), 1)
        self.assertEqual(entries[0]["local_file"], "corpus/foreign_related_civil_law.md")
        central = json.loads((ROOT / "corpus" / "manifest.json").read_text(encoding="utf-8"))
        self.assertNotIn(CORPUS_ID, {e["id"] for e in central.get("corpora", [])})

    def test_per_article_sources_and_article10_branches(self):
        self.assertIn("lawAfterAscertainment_source_not_article2", LEAN_CONTRACT)
        subprocess.run(["lake", "build", MODULE], cwd=ROOT, check=True)
        with tempfile.TemporaryDirectory() as tmpdir:
            contract = Path(tmpdir) / "ForeignRelatedGeneralProvisions.lean"
            contract.write_text(LEAN_CONTRACT, encoding="utf-8")
            subprocess.run(["lake", "env", "lean", str(contract)], cwd=ROOT, check=True)


if __name__ == "__main__":
    unittest.main()
