"""Replay the cooperative exit checks against the compiled public module."""

from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROBE = r"""
import CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement

namespace CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement
open CnLaw CnLaw.Organization CnLaw.Semantics.Cooperative.MembershipExit
open CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence

-- 仅比较引文，旧模型以施行日定位，不据此断言两个版别键相等。
#guard contractTerms.quotation == continued.quotation
#guard refundTerms.quotation == allocation.quotation
#guard allocation.reading.supporting.any (fun s => s.source.quotation == burdenTerms.quotation)

end CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement
"""


class CooperativeExitProjectionTests(unittest.TestCase):
    def test_cooperative_exit_projection(self):
        subprocess.run(
            ["lake", "build", "CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "--stdin"], cwd=ROOT, input=PROBE, text=True, check=True,
        )
