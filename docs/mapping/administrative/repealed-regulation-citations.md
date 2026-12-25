## 五处现行行政法规仍援引已废止的行政法规

行政法规扫描器把「被援引法规是否已废止」建立在废止登记表的 `repealed_on` 字段上，
但固定镜像中有 80 部已废止法规该字段为空，因此被静默跳过。本专题核验其中五处
**援引方现行有效、被援引法规已整体废止**的条文。

新增模块 `CnLaw.Semantics.Administrative.RepealedReference.CitedRepealedRegulations`，
命名空间 `CnLaw.Semantics.RepealedRegulationCitations`。固定语料 `lexifina/china-law@8cfb75cf`
及国务院令第 747 号官方文本，核验基准日 2026-12-12。

| 援引方（现行有效，当前版本生效日） | 所援引的已废止法规（初施行日 → 废止日） | 废止依据 |
| --- | --- | --- |
| 《城镇集体所有制企业条例》第 20 条（2016-02-06） | 《企业法人登记管理条例》（1988-07-01 → 2022-03-01） | 《市场主体登记管理条例》第 55 条（2022-03-01） |
| 《废弃电器电子产品回收处理管理条例》第 22 条（2019-03-02） | 《公司登记管理条例》（1994-07-01 → 2022-03-01） | 《市场主体登记管理条例》第 55 条（2022-03-01） |
| 《规章制定程序条例》第 34 条（2018-05-01） | 《法规规章备案条例》（2002-01-01 → 2024-11-01） | 《法规规章备案审查条例》第 26 条（2024-11-01） |
| 《金融机构撤销条例》第 34 条（2001-12-15） | 《非法金融机构和非法金融业务活动取缔办法》（1998-07-13 → 2021-05-01） | 《防范和处置非法集资条例》第 40 条（2021-05-01） |
| 《医疗事故处理条例》第 60 条第 2 款（2002-09-01） | 《计划生育技术服务管理条例》（2001-10-01 → 2021-09-09） | 2021-09-09 国务院令第 747 号废止决定 |

结构与证明：五处现行条文均封装为结构化记录 `RepealedCitationRecord`（绑定独立目标标识 `RepealedTargetId`、援引方当前版本生效日、被援引法规最初施行日与废止生效日及四份官方废止依据支撑）。通用判定函数 `targetInForceOn` 与 `targetRepealedBy` 由 `target_in_force_iff`、`target_repealed_iff` 与 `target_in_force_and_repealed_disjoint` 全称刻画；`all_five_targets_repealed_by_asOf` 证明五处所引法规在基准日均已整体废止；`five_distinct_repealed_targets` 直接对 `targetId` 去重计数证成五处分别指向五部不同法规；`all_five_targets_in_force_at_citing_edition` 同时核验起日下界与止日上界，证明援引方当前版本生效时被援引法规均处于有效期内；边界对照由 `registration_regulation_not_in_force_before_effective`、`registration_regulation_in_force_before_repeal`、`registration_regulation_repealed_on_stop_day` 与 `verdict_depends_on_date` 证成。

**失效类型说明**：与法律修订引发的条号位移不同，这里失效来自被援引法规的整体废止，
不存在「改指同法另一条」的补正路径，只能改指承继规范或由制定机关修改条文。

模型只判断「被援引法规在援引方当前版本生效日是否处于有效期内」以及「在基准日是否已整体废止」两个事实；
不判断个案应适用哪部承继规范，不认定瑕疵属于立法技术瑕疵、解释空白还是有意留白。

## 查重与覆盖说明

`results/admin_regs/faults.jsonl` 现有 57 条 `refToInactive`，但**不含本专题五处**：
扫描器 `build_repealed_registry` 只接受 `repealed_on` 非空的废止条目，
而这五部法规在 `corpus/catalog/admin_regulations_lock.json` 中 `repealed_on` 与 `repealed_by` 均为空
（`reconciliation_reason` 为 `mirror_repeal_confirmed`）。这不是个别遗漏：
99 部已废止行政法规中只有 19 部填了废止日期。本专题聚焦行政法规层「被援引法规整体废止」核验，
与仓内既有按条号位移核查的专题不重复。
