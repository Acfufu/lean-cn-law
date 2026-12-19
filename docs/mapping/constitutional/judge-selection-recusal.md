## 法官遴选、任职回避与惩戒程序

模块 `CnLaw.Semantics.Constitutional.JudgeSelection.Recusal`，命名空间 `CnLaw.Semantics.Constitutional.JudgeSelection.Recusal`。见[模型](../../../CnLaw/Semantics/Constitutional/JudgeSelection/Recusal.lean)和[登记分片](../../../data/semantic_coverage/judge-selection-recusal.json)。

[《中华人民共和国法官法》](https://wb.flk.npc.gov.cn/flfg/PDF/2806a7bac49440149371565183ee27e3.pdf)（`cn_02_026`）于 2019-04-23 修订，2019-10-01 施行。全国人大常委会公报所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/法官法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明该版本。检索 2026-08-28 后至 2026-12-18 的修改、废止决定，未发现本法变更。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)不涉及本法。

| 条文 | 核验事项与边界 | 定理 |
| --- | --- | --- |
| 16、48 | 对任意已核实且总人数为正、代表人数不超过总人数的名单，省级遴选委员会达标当且仅当法官代表人数的 3 倍不少于总人数（至少 1/3），惩戒委员会达标当且仅当其 2 倍不少于总人数（至少 1/2）。各自低于门槛时判为不达标。5 人中有 3 名代表时两项均达标，2 名时仅遴选达标。核对恰达门槛及增减 1 人。名单未核实、总人数为零或代表人数超过总人数时，两项均待核。 | `invalid_roster`、`judge_selection_quota_iff`、`judge_discipline_quota_iff`、`quota_edges`、`quota_difference` |
| 16、17 | 省级委员会审核初任人选专业能力，与一般到基层任职分别核对。上级法院一般逐级遴选，最高、高级法院可以从下两级遴选。两条路径均核下级任职年限和相关经历。 | `general_placement`、`ordinary_route`、`two_levels` |
| 20 | 逐项检查 8 项提请事由。本人申请尚待批准且其他事由均排除时，提请义务未决。批准与未申请并存时也未决。 | `proposal_iff`、`no_ground_iff`、`approval_matters` |
| 23 | 夫妻、直系血亲、三代以内旁系血亲或近姻亲同时任职，逐对核同院、同庭及上下相邻两级的职务。旁系第 2、3 代在内，第 4 代在外。相邻两级限双方各任院长或副院长。 | `kin_edges`、`peer_readings`、`same_division`、`adjacent_only` |
| 24 | 逐人核配偶、父母、子女。辖区内律所合伙人或设立人独立触发任职回避。另核辖区内以律师身份代理诉讼、辩护和为诉讼案件当事人提供其他有偿法律服务。 | `outside_family`、`local_firm`、`counsel`、`paid_service_readings` |
| 42、20 | 优秀、称职、基本称职、不称职均可作为调整等级、工资及奖惩、免职、降职、辞退的依据。引用等次与记录不符时未决。另核经考核不能胜任这一提请事由。 | `all_uses`、`assessment_and_proposal` |
| 49 | 惩戒委员会审议惩戒事项时，当事法官有权申请有关人员回避、陈述、举证、辩解。申请结果另核。 | `participation` |

### 待法学复核的问题

- 第 23 条第 1 款第 2 项用“和”连接院领导与审判员。夫妻二人在同院不同庭仅任审判员，按并列清单读法落入禁止范围，按院领导与审判员配对的读法则不落入。若改为同庭，第 3 项可独立适用。
- 第 24 条第 1 款第 2 项按辖区限制及于两类服务建模。亲属未以律师身份为诉讼案件当事人提供其他有偿法律服务时，是否触发回避取决于律师身份是否也修饰后一分句。[最高人民法院《人民法院工作人员近亲属禁业清单》第 2 条](https://www.court.gov.cn/zixun/xiangqing/329101.html)涉及亲属禁业，供对照，未据此确定法官的回避义务。

两例均假定没有其他独立触发事由，读法未定时结果未决。这里只提出文义复核问题，未认定法律缺陷。主体、材料一致性、亲属关系、辖区及任职年限是否达标由外部核定。偏离一般路径本身不足以推断违法。模型不决定任免或处分。仅覆盖表列分句，8 条均缺少可供整条机器对照的唯一已审核快照。
