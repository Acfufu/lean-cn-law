## 地方政府的组成、决策与机构设置

模块 `CnLaw.Semantics.Constitutional.LocalOrganization.GovernmentStructure`，命名空间 `CnLaw.Semantics.LocalOrganization.GovernmentStructure`。

[《中华人民共和国地方各级人民代表大会和地方各级人民政府组织法》](https://wb.flk.npc.gov.cn/flfg/PDF/44f2b4433377411b91c4ea4e29ef34df.pdf#page=13)（`cn_02_001`）于 2022-03-11 修正，[修改决定](https://big5.www.gov.cn/gate/big5/www.gov.cn/xinwen/2022-03/12/content_5678640.htm)自 2022-03-12 施行。全国人大常委会公报所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/地方各级人民代表大会和地方各级人民政府组织法` 一致。

每次核同一机关、同一事项。外部事实须先核实，冲突证据按未定输入。仅判断所列要件，不能据此认定行为整体效力。第70条前两款只支持正职对应，第78条不核会议成员或召集程序，第85条沿用已有派出机关模型，证明中未改变的必要证据按已核实处理。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 70(3) | 乡和民族乡设乡长、副乡长，镇设镇长、副镇长。普通乡任一职明确未设则否，两职均已设才肯定，其余待核。正副职均已设置时，只有民族乡还要核乡长是否为建立民族乡的少数民族公民。该资格未核时结果未定。 | `ethnicTownship_posts_iff`, `rural_qualification_boundary`, `ordinary_township_posts_status`, `town_posts_iff` |
| 72 | 政府法定任期与第9条人大任期同为5年。报4年或6年均不符，缺值未定。仅比较年数，不推算届满日。 | `government_term_matches_congress`, `government_term_edges` |
| 77(1)–(2) | 按第70条各款配对正职。对全部十一类区划，负责和主持政府工作的职名均须与本级正职相符。任一职名缺失则待核，两项齐备但有一项不符则否。限通常分工，未核代理。 | `county_chief_both_roles`, `local_head_roles_by_unit`, `head_evidence_missing` |
| 78 | 县级以上含县级。重大问题须由常务会议或全体会议讨论决定。县长主持工作仍不能替代会议。层级或重大性未确认时，本项未定。 | `major_decision_meeting_iff`, `county_chief_cannot_replace_meeting` |
| 79(3) | 两组政府的工作部门设立、增加、减少或合并均核依程序报请批准及向本级人大常委会备案。合并已报批但备案待核，结果未定。部门归属及“等”的范围需外核。 | `department_change_requirements`, `department_merger_filing` |
| 83(1)–(2) | 本级统一领导与依法接受业务指导或领导并存。省、自治区、直辖市只核国务院主管部门的业务关系，自治州、县、自治县、市、市辖区只核上级政府主管部门的业务关系。部门身份或法律、行政法规依据未确认时未定。 | `municipality_city_directions`, `department_direction_by_unit`, `department_direction_scope` |
| 85(1) | 省、自治区设派出机关须有必要性并经国务院批准。省的证明改变必要性和批准决定，自治区的证明改变批准机关身份，缺失身份未定。 | `province_dispatch_necessity`, `region_dispatch_approver` |
| 85(2) | 县、自治县设区公所须有必要性并经省、自治区或直辖市政府批准。以县为例，省政府批准仍须核必要性，一般市政府批准不满足本款。 | `county_office_approval_area` |
| 85(3) | 市辖区、不设区的市设街道办事处须经上一级政府批准。以市为例，同时核不设区和直接上级关系，必要性不影响本款结果。 | `street_office_direct_superior` |

第79条第3款没有点名批准机关。报请批准不等于已获批准。另见[《地方各级人民政府机构设置和编制管理条例》第9条](https://xzfg.moj.gov.cn/law/download?LawID=189&t=1794119956717&type=pdf#page=3)（第30条规定自 2007-05-01 施行）。行政机构设立、撤销、合并等另有本级提出方案、上一级机构编制管理机关审核后报上一级政府批准的程序。模型不把“撤销”自动归入“减少”，也不核条例程序。
