"""Replay the preschool funding checks against the compiled public module."""

from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROBE = r"""
import CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence

namespace CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence
open CnLaw.Organization
open CnLaw.Semantics.Administrative.Preschool.FundingAndFees
open CnLaw.Organization.FactStatus
open CnLaw
open CnLaw.Semantics.Administrative.Preschool.FiscalOversight (fundControls)
open CnLaw.Semantics.Constitution.LocalOrgans (Level)

#guard financialManagementProjection.actor == "幼儿园"
#guard financialManagementProjection.decode "依法建立健全财务、会计及资产管理制度，严格经费管理，合理使用经费，提高经费使用效益" == some financialManagement.expected
#guard financialManagementProjection.decode "依法建立健全财务、会计制度，严格经费管理，合理使用经费，提高经费使用效益" == none
#guard financialDisclosureProjection.actor == "幼儿园"
#guard financialDisclosureProjection.decode "按照有关规定实行财务公开，接受社会监督" == some financialDisclosure.expected
#guard financialDisclosureProjection.decode "按照有关规定实行财务公开" == none
#guard publicGardenAuditProjection.actor == "县级以上人民政府教育等有关部门"
#guard publicGardenAuditProjection.decode "加强对公办幼儿园的审计" == some publicGardenAudit.expected
#guard publicGardenAuditProjection.decode "加强对民办幼儿园的审计" == none
#guard annualDutiesProjection.actor == "民办幼儿园"
#guard annualDutiesProjection.decode "每年应当依法进行审计，并向县级人民政府教育行政部门提交经审计的财务会计报告" == some annualDuties.expected
#guard annualDutiesProjection.decode "每年应当依法进行审计，并向县级人民政府教育行政部门提交财务会计报告" == none
#guard annualDutiesProjection.proceduralTiming == some "每年"
#guard annualDutiesProjection.decode "每年应当依法进行审计" == none
#guard annualDutiesProjection.decode "每年应当依法进行审计，并向市级人民政府教育行政部门提交经审计的财务会计报告" == none
#guard controlSystemsProjection.actor == "县级以上人民政府及其有关部门"
#guard controlSystemsProjection.decode "建立健全学前教育经费预算管理和审计监督制度" == some controlSystems.expected
#guard controlSystemsProjection.decode "建立健全学前教育经费预算管理制度" == none
#guard fundBanActions.expected .encroachment == [.encroach]
#guard fundBanActions.expected .diversion == [.misappropriate]
#guard fundBanActions.expected .illegalCharge == [.receive]
#guard fundBanActions.expected .illegalLevy == [.assign]
#guard fundBansProjection.actor == "任何单位和个人"
#guard fundBansProjection.decode "不得侵占、挪用学前教育经费，不得向幼儿园非法收取或者摊派费用" == some fundBans.expected
#guard fundBansProjection.decode "不得侵占、挪用学前教育经费，不得向幼儿园收取或者摊派费用" == none
#guard fundBansProjection.decode "不得侵占、挪用学前教育经费，不得向幼儿园非法收取费用" == none

end CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence
"""


class PreschoolFundingProjectionTests(unittest.TestCase):
    def test_preschool_funding_projection(self):
        subprocess.run(
            ["lake", "build", "CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "--stdin"], cwd=ROOT, input=PROBE, text=True, check=True,
        )
