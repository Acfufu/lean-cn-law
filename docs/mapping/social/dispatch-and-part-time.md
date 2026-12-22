## 自设劳务派遣与非全日制用工的边界

模块 `CnLaw.Semantics.Social.SpecialEmployment.DispatchAndPartTime`，命名空间 `CnLaw.Semantics.Social.SpecialEmployment.DispatchAndPartTime`。

[《中华人民共和国劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（`cn_06_018`）[2012-12-28 修正公布，2013-07-01 起施行](https://hrss.sz.gov.cn/gkmlpt/content/5/5529/post_5529672.html)。2026-12-19 核对第 67 至 72 条，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/劳动合同法` 一致。检索未发现 2026-08-28 后通过的新修订。

一家单位使用短工时劳动者，要先分清谁设立派遣单位、劳动者被派到哪里。即便工时符合通常标准，也不能由此认定派遣合法。[《中华人民共和国劳动合同法实施条例》](https://www.bypc.gov.cn/zfxxgk/bmdwxzjd/bmdw/qrsj/fdzdgknr/lzyj/zcfg/art/2023/art_607298794a0645aca448f4f6364f1887.html)第 28 条涉及出资或合伙设立，第 30 条禁止派遣单位以非全日制形式招用被派遣劳动者。两条仅供衔接，模型不裁定出资归属或招用合法性。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 67 | 对已核定的用人单位，须有设立关系，且所查派遣单位向本单位或所属单位派遣劳动者。任一去向已证即可满足方向条件。缺少设立关系只否定这一组合。 | `self_dispatch_conditions` |
| 68 | 以小时计酬为主，同一单位一般日均不超过 4 小时，每周累计不超过 24 小时。总分钟数与 240 乘计入日数比较，周上限为 1440 分钟。两处均含等号，日均分子多 1 分钟也不舍去。 | `part_time_pattern_exact`、`part_time_hour_edges` |
| 68 | 日均期间与日数由外部核定。零日数按缺证处理。日均或周累计缺证时，其他必要条件明确不满足仍可否定通常标准，否则待核。 | `part_time_missing_hours`、`part_time_unknown_week` |
| 69 第 1 款、70 | 双方可口头订约。只要约定试用期即触及禁令，无须已履行。 | `part_time_oral_and_trial` |
| 69 第 2 款 | 已有合同的劳动者可与 1 个或更多单位订约。另查后约是否影响先约履行。单位数不明仍可核影响，填 0 与场景矛盾，两项均待核。 | `part_time_concurrent_rights`、`part_time_contract_scope` |
| 71 | 任一方可随时通知对方终止。另列是否已通知、终止时单位不付经济补偿的规则是否触发。已通知而终止未明时，最后一项待核。 | `part_time_notice_effects` |
| 72 第 1 款 | 对照用人单位所在地政府规定的最低小时工资，等额达标，少 1 分即低于正下限。任一标准缺证则待核。 | `part_time_rate_exact`、`part_time_rate_missing` |
| 72 第 2 款及两款对照 | 结算支付周期按核定日数比较，0 表示当日结清，14、15 日均在限内，16 日超限。小时标准达标不能抵消超期。 | `part_time_cycle_exact`、`part_time_pay_edges` |

第 68 条的“一般”不直接决定个案身份。平均期间、订约先后、履行影响与实际终止须独立查明。第 67、69 至 72 条的主体不符或身份未明时，个案输出待核。相互冲突的证据按该事实未核定输入。模型不判断合同整体效力、其他赔偿或行政处罚。
