## 企业或社会团体从未给标准编号，逾期未改时能撤销什么？

模块 `CnLaw.Semantics.Economic.MarketDuties.StandardNumbering`，命名空间 `CnLaw.Semantics.MarketDuties.StandardNumbering`。

[《中华人民共和国标准化法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_d7040b9f1d0f4980a0e55089a57bf37d.html)（`cn_05_007`）于 2017-11-04 修订，依第45条自 2018-01-01 施行。两条各一款，核对固定语料 `corpus/national/cn_05_007/articles` 的第024条和第042条。

| 条文 | 判断与边界 | 证明 |
| --- | --- | --- |
| 第24条两句 | 标准须按规则编号，规则由国务院标准化行政主管部门制定并公布。无号或违规编号都违反义务。已有号但规则符合性待核时保留待定。 | `breach_classification` |
| 第42条前段 | 由外部核定社会团体、企业及其团体标准或企业标准的适用关系。原违反成立时标准化行政主管部门应责令限改。首段输出回看原义务，不要求重复下令。 | `order_and_publication` |
| 第42条后段 | 有效限令的最后允许时点仍在期内。严格超过且同一违反持续，才触发省级以上人民政府标准化行政主管部门撤号并在标准信息公共服务平台公示。任一必要条件被否定即排除后段，其余未决情形保留待定。 | `deadline_boundary`、`order_evidence`、`target_status`、`escalation_iff`、`missing_object_iff`、`never_numbered`、`follow_up_partition` |

查明没有有效限改令时，不能认定逾期。限令效力或期限待核时，逾期也待核。即使限令待核，若已按期改正，仍可排除后段措施。

假设企业标准从未编号，限改末时点为 10。时点 11 仍无号，两项措施的文字条件均成立，但撤号无标的。若改为使用一个仍不合规则的号码，则有标的。若只确认违反持续而不知有无编号，标的待核。两项措施并列，无号时能否单独公示留待解释，不推导废止标准。限令效力、期限计算、逾期后补正、复发及其他救济另核。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_007 --articles 24 42` 复查三条抽取记录。运行 `lake env lean CnLaw/Semantics/Economic/MarketDuties/StandardNumbering.lean` 核验定理和文末各例。
