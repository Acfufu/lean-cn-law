## 退役残疾军人生活达到当地平均水平，能否抵销安置迟延？

[《中华人民共和国国防法》](https://xzca.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_b0172c706da44ac1a2b19ab25fb13a90.html)（cn_02_031）于 2020-12-26 修订，依第73条自 2021-01-01 施行。第64条和第65条两款与固定语料逐款一致。

模块 `CnLaw.Semantics.Constitutional.NationalDefense.Resettlement`，命名空间 `CnLaw.Semantics.NationalDefense.Resettlement`。

按第65条第2款的两项要求分别核查，生活达标不能使迟延变为及时。以一名因公致病、已退出现役的残疾军人为例，候选主体是县级人民政府。若接收安置已认定迟延，生活水平与当地平均值同为100，则生活下限达标，及时性未达标。反过来，及时接收安置而生活水平仅为99、平均值为100，仍有一项未达标。

| 条款及投影 | 逐项核查 | 定理 |
| --- | --- | --- |
| 第64条第1款 `generalProjection` | 国家建立保障制度不以个案退役为条件。对退役军人妥善安置和维护合法权益均不要求残疾。 | `safeguards_by_item`、`veteran_placement` |
| 第65条第1款 `disabilityProjection` | 国家和社会抚恤、优待残疾军人，依法特别保障生活和医疗。即使第2款所列原因全部排除，本款仍按残疾军人身份判断。 | `other_cause` |
| 第65条第2款 `localProjection` | 本模型采用以下读法。同一残疾军人已退役，因战或因公与致残或致病至少有一组因果联系成立。人民政府须为县级或以上。同级其他主体不满足条件。必要项否定即排除本款，其他材料不足时保留待核。 | `local_iff`、`excluded_iff`、`scope_first`、`illness_pending` |
| 第65条第2款履行 | 及时接收安置与生活下限须同时满足。等于平均值即达下限。任一比较值缺失，生活下限待核，及时性仍单列。 | `both_met_iff`、`floor_boundary`、`missing_comparison` |

用 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_031 --articles 64,65` 对照三款，再用 `lake env lean CnLaw/Semantics/Constitutional/NationalDefense/Resettlement.lean` 复现 `review.expected` 算例。三款均按完整原句映射，单独核对主体与行为。删去妥善安置或医疗保障、把下限改为严格高于平均值，均无法按原句解码，须保留待核。第65条第2款按抽取记录将“及时接收安置残疾军人”还原为原文“及时接收安置”，另核主体、条件、退役后时点和生活下限。

生活水平须由外部提供同地区、同期、同指标且按同一尺度精确换算的整数，不可比时留空。数值仅作比较，不代表给付金额。退役、残疾军人身份、因果联系、机关与层级、及时性均须另核。这里不确定具体管辖、期限、妥善程度、医疗标准、救济或责任。
