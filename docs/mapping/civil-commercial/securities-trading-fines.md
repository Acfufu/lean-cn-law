## 证券交易违法的罚款幅度与直接责任人员

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesTradingPenalties.FineBands`，命名空间 `CnLaw.Semantics.SecuritiesTradingPenalties`。

[《中华人民共和国证券法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)（cn_03_013）于2019-12-28修订公布，2020-03-01施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8)列至2019年修订。2026-12-19检索未见2026-08-28后通过的新修订或废止决定。商务部转载的全国人大网文本中，所引8段与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

同一违法行为，先核对主体、转致规定和证据一致性。第190、198条单列下表中的影响或履行缺陷，第191至194条将相应违法事实整体交由外部核定。适用前提不成立、待核或材料矛盾时，不给出相应罚款幅度，不能推断免责。人员查询另须核定所查者是直接负责的主管人员或其他直接责任人员。

| 条款 | 核验边界（金额单位为万元） | 证明 |
| --- | --- | --- |
| 190 | 违反转致规定采用程序化交易，影响交易所系统安全或正常交易秩序之一即足。二者均否才否定影响，其余待核。行为人50至500，人员10至100。 | `securities_program_impact`、`securities_program_bands` |
| 191(1) | 知情人或非法获取者违法从事内幕交易，所得门槛50。单位违法的人员另罚20至200，即使单位所得待核仍可查人员幅度。 | `securities_insider_scale`、`securities_insider_staff` |
| 192 | 违法操纵市场，所得门槛100。单位违法的人员另罚50至500。 | `securities_manipulation_scale`、`securities_manipulation_staff` |
| 193(1) | 违法编造、传播虚假信息或者误导性信息并扰乱市场，所得门槛20。 | `securities_misinformation_scale` |
| 194 | 证券公司及其从业人员违法损害客户利益，所得门槛10。 | `securities_clientharm_scale` |
| 191至194的上述各档 | 无所得按已核定0分处理，所得待核不给幅度。门槛前1分用固定档，等值改用倍数档，再增1分则下限增1分、上限增10分。 | `securities_gain_missing`、`securities_gain_switch` |
| 198 | 证券公司完全未履行适当性义务，或已履行但不合规定，任一足够。同一具体义务两项都肯定视为记录矛盾，均否才否定缺陷，未肯定且未排尽则待核。公司10至100，人员只给上限20。 | `securities_suitability_failure`、`securities_suitability_bands` |

按本条组文义，“以上”“以下”含本数，“不足”不含本数。以整数分计算，固定档为门槛的1至10倍，倍数档为违法所得的1至10倍。因此切换时上下限相接。上述范围不决定实际罚款，未处理第191条从重及第2款转引、第193条其他款、没收、警告或许可处置。第45、53、55至57、88条仅说明转致关系，本专题不判断这些条文是否违反。
