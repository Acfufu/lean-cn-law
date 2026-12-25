"""Replay the rural land use checks against the compiled public module."""

from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROBE = r"""
import CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence

namespace CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence
open CnLaw.Organization
open CnLaw.Semantics.RuralRevitalization.LandUse
open CnLaw.Semantics.Economic.RuralRevitalization.GovernanceIntegration

#guard integrationProjection.decode "协同推进乡村振兴战略和新型城镇化战略的实施，整体筹划城镇和乡村发展，科学有序统筹安排生态、农业、城镇等功能空间，优化城乡产业发展、基础设施、公共服务设施等布局，逐步健全全民覆盖、普惠共享、城乡一体的基本公共服务体系，加快县域城乡融合发展，促进农业高质高效、乡村宜居宜业、农民富裕富足" ==
    some integrationFacts.expected
#guard layoutProjection.decode "优化本行政区域内乡村发展布局，按照尊重农民意愿、方便群众生产生活、保持乡村功能和特色的原则，因地制宜安排村庄布局，依法编制村庄规划，分类有序推进村庄建设，严格规范村庄撤并" ==
    some layoutFacts.expected
#guard networkProjection.decode "统筹规划、建设、管护城乡道路以及垃圾污水处理、供水供电供气、物流、客运、信息通信、广播电视、消防、防灾减灾等公共基础设施和新型基础设施，推动城乡基础设施互联互通，保障乡村发展能源需求，保障农村饮用水安全，满足农民生产生活需要" ==
    some networkFacts.expected
#guard defectProjection.decode "违背农民意愿、违反法定程序撤并村庄" ==
    some [.will, .procedure]
#guard String.intercalate "，" (layoutMap.entries.map Prod.fst) ++ "，" ++
    String.intercalate "、" (defectMap.entries.map Prod.fst) ++ "。" == merger.reading.source.quotation

end CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence
"""


class RuralLandUseProjectionTests(unittest.TestCase):
    def test_rural_land_use_projection(self):
        subprocess.run(
            ["lake", "build", "CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "--stdin"], cwd=ROOT, input=PROBE, text=True, check=True,
        )
