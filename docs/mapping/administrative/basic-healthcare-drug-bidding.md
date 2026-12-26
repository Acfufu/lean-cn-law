---

## 药品采购违法竞标，未中标会怎样？个人罚款按什么算？

[《中华人民共和国基本医疗卫生与健康促进法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_284ca04787a946ecbb4161718dfd04f2.html) · cn_04_071 · 2019-12-28 通过 · 第 110 条规定 2020-06-01 施行 · [全国人大现行有效法律目录第 15 页](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15)

模块 `CnLaw.Semantics.Administrative.BasicHealthcare.DrugBidding` · 命名空间 `CnLaw.Semantics.BasicHealthcare.DrugBidding`

假设投标人串通竞标，成本还没核定。串通已足以触及第 62 条禁令。即使未中标，第 103 条的责令改正和没收违法所得仍有依据，中标无效和两层罚款则缺少中标条件。情节严重时，按分号分隔的并列读法还要取消投标资格并公告。若把中标条件延伸到末句，未中标者的结果会改变。后者是用来检查影响的限缩假设，两种读法均待法学复核。

| 条款 | 要核对的事实和结果 | 定理 |
| --- | --- | --- |
| 62(1)、62(2) 首句 | 国家监测价格、调查成本价格、监督检查、依法查处和维护价格秩序，与分类采购管理指导分别登记。调查本身不能证明某投标人违法。 | `procurement_separate` |
| 62(2) 次句 | 对同一次药品采购投标，报价严格低于可比成本才命中低价项。等价不命中。欺诈、串通、滥用市场支配地位、其他已核定禁止方式任一成立即可。未知成本或开放项不能当成否定。 | `price_boundary`, `breach_iff`, `excluded_iff`, `cost_pending` |
| 103 第 1 款前段 | 分别核改正没收、无效及单位罚款、取消资格并公告。另查拟决定机关是否同时为县级以上和人民政府医疗保障主管部门。 | `response_status`, `authority_iff`, `authority_rejected` |
| 103 第 1 款末段 | 中标时两种读法一致。未中标且违法和严重均成立时，结果分歧。并列读法下，以整月提出的期限在 24 至 60 个月内且须公告。 | `losing_divergence`, `winner_agreement`, `exclusion_status` |
| 103 第 1 款中段 | 法定代表人、主要负责人、直接负责的主管人员和其他责任人员逐人核查。单位罚款按中标项目金额的 5‰ 至 10‰，个人按单位罚款的 5% 至 10%，均含两端。 | `covered_status`, `unit_bounds`, `personal_bounds` |
| 103 第 1 款中段 | 联合核验中标、违法、人员和两层金额。项目额待查时，已知个人比例越界仍能否决方案。个人金额落在项目额的 1/4000 至 1/1000 内仅是必要条件。 | `joint_iff`, `joint_rejected`, `missing_project`, `personal_envelope`, `unit_choice_matters` |

例如中标项目 100000 元，单位罚款 500 元时，个人罚款 25 元正好达下限。改为单位罚款 1000 元，个人下限升至 50 元，原方案不通过。金额以分输入并交叉相乘，不推定取整方式或具体裁量。人员身份、等外方式、成本口径、严重性和违法所得由外部核定。期限换算不限定裁量步长。表中不处理救济程序、其他法律竞合或实际执行。

四个投影按第 62 条两款三句及第 103 条一款登记。第 103 条抽取的两项条件按原序保存，语义取或。抽取字段未单列“违反本法规定”和机关，首个处罚词项保留从违反本法到责令改正的完整原文，机关资格和违法事实由模型另核。机关级别或部门身份待核且无否定事实时，机关与事由的联合判断仍待核。复现时在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_071 --articles 62,103`，再以 `lake env lean CnLaw/Semantics/Administrative/BasicHealthcare/DrugBidding.lean` 核对文末算例。
