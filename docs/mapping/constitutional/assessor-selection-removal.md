## 人民陪审员的选任、任期与免职提请

模块 `CnLaw.Semantics.Constitutional.PeopleAssessors.SelectionRemoval`，命名空间 `CnLaw.Semantics.PeopleAssessors.SelectionRemoval`。

[《中华人民共和国人民陪审员法》](https://www.court.gov.cn/shenpan/xiangqing/94492.html)（`cn_02_044`）于 2018-04-27 通过、公布并施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=6)截至 2026-03-12 列此版。2026-12-18 核对最高人民法院公布的全文，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/人民陪审员法` 一致。检索 2026-08-28 后的修改决定，未见本法修正或废止。

各项事实分为成立、否定、未定。单项证据缺失或冲突时填未定。年龄不明可留空，其他人数和拟定年数须经核定。以下只判断所列条件，不能据此推断已经任命或免职。

| 条款 | 事实与边界 | 证明 |
| --- | --- | --- |
| 第 5 条 | 公民须拥护宪法、年满 28 周岁、遵纪守法、品行良好、公道正派且身体能正常履职。27 岁不达标，28 与 29 岁同过年龄线。年龄不明时其余要件仍可否定合取。 | `assessor_positive_iff`, `assessor_age_edges` |
| 第 6 条 | 人大常委会组成人员、所列 6 类机关工作人员、律师等 4 类职业、其他因职务不适宜者，任一即不能担任。只有逐项明确排除，才能认定没有身份障碍。 | `assessor_occupation_iff`, `assessor_occupation_negated_iff` |
| 第 7 条 | 刑罚、开除公职、律师或公证员执业证书被吊销、纳入失信被执行人名单、因惩戒免职均独立禁任。其他严重违法违纪还须可能影响司法公信。排除禁任须前五项均明确为否，末项两个要件中至少一个明确为否。 | `assessor_history_iff`, `assessor_history_negated_iff` |
| 第 5–7 条 | 按一般条件通过须同时具备第 5 条第 1 款条件、达到高中程度并排除两类禁限。其余条件均满足但文化程度低于高中时留待核查例外。各项身份均未证实且至少一项待核时，即使其余条件齐备，审查也须待核。 | `assessor_screening_iff`, `assessor_screening_raw_iff`, `assessor_screening_occupation_pending`, `assessor_education_open` |
| 第 8 条 | 有对应同级人大的基层法院按案件需要提请，同级人大常委会随后确定。名额不低于本院法官数的 3 倍，含本数。 | `assessor_quota_iff`, `assessor_quota_edges` |
| 第 9 条 | 司法行政机关会同基层法院、公安机关，从辖区常住居民名单随机抽选至少拟任命数的 5 倍，含本数。抽选后须审查资格并征求意见。 | `assessor_initial_iff`, `assessor_initial_edges` |
| 第 10 条 | 初选后由司法行政机关会同基层法院从审查通过名单再随机抽选，随后由基层法院院长向同级人大常委会提请任命。 | `assessor_second_draw_iff` |
| 第 11 条 | 第 2 款只查总量。个人申请与组织推荐产生的陪审员合计去重，人数乘 5 不超过名额数，恰好 1/5 通过。零名额时比例未定。第 1 款只用于确定计数范围。 | `assessor_fifth_iff`, `assessor_fifth_edges` |
| 第 13 条 | 拟定 4 年或 6 年均不符。5 年且不连任才按一般规则通过。5 年连任或连任事实不明留待核查。 | `assessor_term_iff`, `assessor_term_edges` |
| 第 27 条 | 第 1 款查本人有正当理由申请辞职、第 6 或 7 条禁限、无正当理由拒绝参审并影响正常审判、违反审判规定且徇私舞弊造成错判或其他严重后果。在任且任一项经所在基层法院会同司法行政机关查证属实，才触发院长提请同级人大常委会免职。查证须对应同一项，在任身份未确认则未定。 | `assessor_referral_iff`, `assessor_referral_scope`, `assessor_bar_pending` |

例如，拟任命 10 人时初选 49 人不足，50 人达到数量线。若名额为 30 人，申请与推荐共 6 人达到上限，7 人超限。第 19 条的个案抽取见[组庭与评议专题](people-assessors-panel.md)。

[最高人民法院、公安部、司法部答复意见（二）](https://www.court.gov.cn/fabu/xiangqing/488991.html)第 3、6、7、9 问分别涉及初选、申请推荐比例、任内不符条件和届满参审。第 7 问还涉及第 5 条条件丧失、暂停职务及公安机关参与查证。本模型仅核法律第 27 条第 1 款列举的提请条件，不涵盖这些配套要求、第 2 款惩戒、连任例外或届满案件处理。尚无本版唯一已审快照供逐条原文与规则机器对照。
