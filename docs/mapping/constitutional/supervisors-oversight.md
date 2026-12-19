## 监察官考核、奖励与履职监督

模块 `CnLaw.Semantics.Constitutional.Supervisors.Oversight`，命名空间 `CnLaw.Semantics.Supervisors.Oversight`。

[《中华人民共和国监察官法》](https://jjw.bjmtg.gov.cn/jjw/c101692/202603/496ccfc1032c40b58db32f2b5e358717.shtml)（`cn_02_049`）2021-08-20 通过，依第68条自 2022-01-01 施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/监察官法` 一致。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)截至 2026-08-28 列为 2021 年通过。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。检索至 2026-12-18 未见后续修废。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 38(1–2) | 优秀、称职、基本称职、不称职均可作为调整等级、工资以及奖惩、免职、降职、辞退的依据。同期有效记录可重复，空缺或等次冲突时未定。 | `annual_basis`、`unreliable_record` |
| 39 | 年度考核结果须书面通知本人。有异议即可申请复核，通知形式不合要求也不消灭这一权利。 | `notice_and_review` |
| 41(1) | 个人奖励有5项独立事由。即使年度优秀，若仅有有价值的监察建议，仍要核实防止和消除重大风险隐患的显著效果。 | `reward_iff`、`recommendation_effect` |
| 46(1–2) | 打听、过问或说情干预由承办监察官及时上报。未经批准接触法定对象或与其交往由知情监察官及时上报。两款均须登记备案。两款的登记判断都不受报告人资格影响。 | `interference_report`、`contact_report`、`different_reporters`、`interference_registration_eq`、`contact_registration_eq` |
| 47 | 近亲属关系、曾作本案证人、本人或近亲属有利害关系、其他可能影响公正处理的情形，任一成立即须自行回避。有关人员有权要求回避。未主动申请时，监察机关应依法决定回避，无须等待他人要求。承办身份和请求人资格确认后，请求权取决于七项事实中是否有一项成立，与是否主动申请无关。请求人资格未核时，请求权未定。 | `self_recusal`、`authority_decision`、`witness_request`、`recusal_request_eq`、`recusal_request_unverified` |
| 52(1) | 按10项核行为。第9项中，即使事故本身并非违规发生，事后报告失实仍可触发依法处理。追究刑事责任另须构成犯罪。主体确认且分类无冲突时，依法处理取决于十项行为的认定，与是否构罪及第二款两项后果无关。 | `listed_iff`、`criminal_threshold`、`after_accident`、`listed_treatment_eq` |
| 52(2) | 其他违纪违法还须影响队伍形象并损害国家和人民利益。同一行为被同时确认为两款行为，或主体不符、未核时，三项责任判断均未定。 | `other_responsibility`、`unresolved_liability` |
| 55 | 5项例外均排除才确认不得调离。近亲属与事项有利害关系可触发办案回避，同时仍禁止调离。任职回避须另核。 | `transfer_bar_iff`、`recusal_without_transfer` |

按同一人、同一事项和同一时点核实。主体不符或未核时，相应个案判断未定。第46条分别核行为人和报告人。第47条近亲属范围由外部核定，不套用第24条的任职组合。主动申请后的审批程序不在本次判断内。

第41条第1款第2项、第52条第1款第1至8项及第10项由外部按整项认定。第52条第2款的“其他”按同一行为与第1款互斥处理。各项否定只针对所查条件，模型不选定具体处分，也不把考核等次直接换算为人事决定。
