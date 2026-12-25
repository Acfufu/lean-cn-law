"""Replay the criminal reconciliation checks against the compiled public module."""

from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROBE = r"""
import CnLaw.Semantics.Procedural.CriminalProcedurePart2.ReconciliationProcedure

namespace CnLaw.Semantics.Procedural.CriminalProcedurePart2.ReconciliationProcedure
open CnLaw CnLaw.Organization CnLaw.Semantics.CriminalReconciliation
open CnLaw.Semantics.Procedural.CriminalProcedurePart2.JuvenileAndReconciliation
open CnLaw.Semantics.Shared.ActionVocabulary (Action)

-- 以独立写出的抽取动作核对解码结果。
#guard entryProjection.decode "可以和解" == some [.privateThree, .negligentSeven]
#guard barProjection.decode "不适用本章规定的程序" == some [.intentionalBar]
#guard hearingProjection.decode "听取当事人和其他有关人员的意见，对和解的自愿性、合法性进行审查，并主持制作和解协议书" ==
      some [.hear, .review, .draft]
#guard policeProjection.decode "向人民检察院提出从宽处理的建议" == some [.policeSuggestion]
#guard prosecutorProjection.decode "向人民法院提出从宽处罚的建议；对于犯罪情节轻微，不需要判处刑罚的，作出不起诉的决定" ==
      some [.prosecutorSuggestion, .declineMinorNoPenalty]
#guard courtProjection.decode "依法对被告人从宽处罚" == some [.courtLeniency]

end CnLaw.Semantics.Procedural.CriminalProcedurePart2.ReconciliationProcedure
"""


class CriminalReconciliationProjectionTests(unittest.TestCase):
    def test_criminal_reconciliation_projection(self):
        subprocess.run(
            ["lake", "build", "CnLaw.Semantics.Procedural.CriminalProcedurePart2.ReconciliationProcedure"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "--stdin"], cwd=ROOT, input=PROBE, text=True, check=True,
        )
