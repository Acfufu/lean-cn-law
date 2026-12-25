"""Replay the fisheries licensing checks against the compiled public module."""

from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROBE = r"""
import CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence

namespace CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Fisheries.Licensing
open CnLaw.Semantics.Ecology.Fisheries.FisheriesLiability

-- 两种定位方式下分别核引文，不能由同文推出两个日期键可以互换。
#guard String.join (acquisition.quotation.splitOn "\n") ==
  eligibility.quotation ++ String.join (eligibility.reading.supporting.map (·.source.quotation))
#guard localLimit.quotation == localCheck.quotation
-- 固定记录须确实解码为完整列表，不能让抽取失败使下列全称结论空真。
#guard acquisitionProjection.decode "应当具备下列条件：（一）有渔业船舶所有权登记证书、国籍证书和检验证书，不使用船舶从事捕捞作业的除外；（二）渔具、捕捞方法符合有关规定；（三）国务院渔业渔政主管部门规定的其他条件" ==
  some acquisition.expected
#guard limitProjection.decode "批准发放的捕捞许可证应当与上级人民政府渔业渔政主管部门下达的捕捞限额指标相适应" ==
  some localLimit.expected

end CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence
"""


class FisheriesLicensingProjectionTests(unittest.TestCase):
    def test_fisheries_licensing_projection(self):
        subprocess.run(
            ["lake", "build", "CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "--stdin"], cwd=ROOT, input=PROBE, text=True, check=True,
        )
