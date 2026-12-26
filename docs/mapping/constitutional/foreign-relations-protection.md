## 海外保护措施如何合并核对，境内权益保护与管理权能否并存？

模块 `CnLaw.Semantics.Constitutional.ForeignRelations.ProtectionAndJurisdiction`，命名空间 `CnLaw.Semantics.Constitutional.ForeignRelations.ProtectionAndJurisdiction`。

[《中华人民共和国对外关系法》](https://www.fmprc.gov.cn/web/wjb_673085/zfxxgk_674865/zcfg/fl/202306/t20230628_11105189.shtml)（`cn_02_051`）于 2023 年 6 月 28 日通过，依第 45 条自 2023 年 7 月 1 日起施行。[第 37、38 条模型](../../../CnLaw/Semantics/Constitutional/ForeignRelations/ProtectionAndJurisdiction.lean)沿用[原专题](foreign-relations-treaties.md)的单项措施及境内主体判断，补充措施组合、权限选项和行为义务的核对。见[条文登记](../../../data/semantic_coverage/foreign-relations-protection.json)。

| 条款及固定记录 | 核对问题 | 代表定理 |
|---|---|---|
| 第 37 条第 1 款（i_58） | 中国公民和组织各自的海外安全、正当权益，以及防止国家海外利益受威胁、受侵害，分别寻找依法且必要的措施。同一措施须同时满足两项要求，不同目标可以分别由不同措施覆盖。 | `support_exact`、`covered_iff`、`portfolio_iff` |
| 第 37 条第 1 款（i_58） | 清单未确认穷尽时，未找到合格措施的目标仍待核。确认穷尽且某一目标的所有候选均被排除，才判组合覆盖不足。 | `portfolio_pending_iff`、`open_program_pending` |
| 第 37 条第 2 款（i_59） | 体系、工作机制和能力建设分别核实。一次成功的海外保护行动不能证明三方面均已加强。 | `construction_exact` |
| 第 38 条第 1 款（i_60） | 外国人和外国组织在境内的合法权益受保护。违反本条禁止不当然消灭其他合法权益。 | `rights_exact`、`protection_with_breach` |
| 第 38 条第 2 款（i_61） | 外国人入境、停留、居留各有准许与拒绝两个选项。外国组织按活动地点核对管理权限，组织所在地不能替代活动地点。 | `jurisdiction_exact` |
| 第 38 条第 1、2 款（i_60、i_61） | 在境内的外国组织，其合法权益受保护，境内活动也可依法受管理。活动地点待核时，管理权限待核。 | `protection_and_supervision_iff` |
| 第 38 条第 3 款（i_62 两段） | 前段守法义务和后段国家安全、社会公共利益、社会公共秩序三项禁止共用境内主体条件。任一违反即可否定整体遵守，确认违反还须确认境内联系。 | `breach_iff`、`conduct_exact`、`pending_location` |

例如，境外外国人申请入境时，国家有准许和拒绝的权限。此时第 38 条第 3 款的境内义务不适用，既不认定其违反，也不认定其已履行。管理权限不预定个案决定。第 37 条的组合核对用于检查明列目标，不能据此认定国家在个案中违法。海外与境内联系、权益性质、措施合法性和必要性均须另行查明。
