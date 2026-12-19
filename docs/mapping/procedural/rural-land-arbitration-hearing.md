## 农村土地承包经营纠纷仲裁的组庭、开庭与裁决书送达

模块 `CnLaw.Semantics.Procedural.RuralLandArbitration.Hearing`，命名空间 `CnLaw.Semantics.RuralLandArbitration.Hearing`。

[《中华人民共和国农村土地承包经营纠纷调解仲裁法》](https://xxgk.qinshui.gov.cn/xzf/qszrzyj/fdzdgknr/gzdt/202312/t20231208_1900079.shtml)（`cn_09_008`）于2009-06-27通过，自2010-01-01施行。所引法律文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/农村土地承包经营纠纷调解仲裁法` 一致。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=30)列制定版。截至2026-12-18，未检得2026-08-28后修改或废止本法的决定。[2026-11-06修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

¹ 表中第37条第2款出自[《农村土地承包经营纠纷仲裁规则》](https://www.forestry.gov.cn/c/www/gkbmgz/300092.jhtml)，该规则依第62条自2010-01-01施行。第35条只核本请求的缺席处理。配套规则另给出反请求的处理依据，不能从本法未明说就认定程序死锁。反请求能否受理另核。

| 条款 | 条件和结论 | 证明 |
| --- | --- | --- |
| 27(1) | 三人庭按首席共同选、另两席双方各选检查。每席不能选定时改由主任指定。 | `rural_panel_routes` |
| 27(2) | 事实清楚、权利义务关系明确、争议不大且双方同意，才可独任。第二项须同时满足这四项条件和选任程序。双方能共同选定时须共同选定，不能共同选定时依规则第22条第2款由主任指定。 | `rural_sole_consent`、`rural_sole_valid_selection`、`rural_sole_designation`、`rural_sole_joint` |
| 28(1) | 本人为当事人或系当事人、代理人的近亲属，有利害关系，与当事人或代理人有其他关系且可能影响公正，私会当事人或代理人或接受其请客送礼，任一项即须回避。 | `rural_recusal_grounds` |
| 28(2) | 须说明理由。通常在首次开庭前申请。首次开庭后才知悉的，可在末次开庭终结前申请。以首次开庭为0，恰在0知悉并申请不满足严格前后条件。时序缺失、知悉晚于申请或终结不晚于0均待定。 | `rural_motion_window`、`rural_motion_missing`、`rural_motion_edges` |
| 29(2) | 主任决定其他仲裁员回避。主任本人担任仲裁员，是否回避由委员会集体决定。身份未核时两项权限均待定。 | `rural_recusal_authority` |
| 30(3) | 国家秘密、商业秘密、个人隐私、约定不公开均排除时，才确认公开义务。 | `rural_public_duty` |
| 31(1) | 仲裁庭通知须覆盖时间、地点、当事人和其他仲裁参与人。首项仅按提前量判断，至少5个工作日达标，不足5个不达标，日数不明待定。 | `rural_notice_timeliness`、`rural_notice_complete`、`rural_notice_edges` |
| 32 | 申请仲裁后可以自行和解。达成协议才可依本条请求按协议作裁决书或撤回申请。 | `rural_settlement_options` |
| 35(1)–(2) | 书面通知后，无正当理由不到庭或未经许可中途退庭，申请人可被视为撤回，被申请人可受缺席裁决。两个出庭状态同时成立则待定。 | `rural_default_routes`、`rural_default_independent`、`rural_inconsistent_attendance` |
| 35(1) + 37(2)¹ | 被申请人提出反请求，原申请人符合上述条件时，可就反请求缺席裁决。无需先视为撤回。 | `rural_counterclaim_default` |
| 45(2) | 委员会自作出裁决起向各当事人送达。首项仅按工作日数判断，3个以内按期，超过3个逾期，日数不明待定。另须告知起诉权利和期限。 | `rural_service_timeliness`、`rural_award_service`、`rural_service_edges` |

**判断范围**　按同一案件、同一庭次及相应主体核实事实。选任输入是拟用路径，外部提供参与选定的双方身份，模型逐席核对。路径不明或超出两种法定路径时，将路径及参与情况填未核定。回避申请按事件先后判断，序号不代表天数。规则第38条规定开庭时询问回避意愿，模型不据此推定此前已知的事由可延期提出。

**期间与衔接**　工作日由外部依实际日历核定。第31条取各通知对象中最短的法定提前量，不据此推定已书面通知或答辩期已满。第45条按规则第58条第2款不计起日，同日稍后送达计0。第11条调解书签收、第44条多数意见、第47条结案延期和第48条起诉与生效见[受案、调解与裁决](rural-land-arbitration-scope-award.md)。许可成立不表示已经行使。
