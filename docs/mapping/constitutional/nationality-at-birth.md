## 在国外出生的孩子，何时适用国籍法第五条但书？

模块 `CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth`，命名空间 `CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth`。

[《中华人民共和国国籍法》](https://www.nia.gov.cn/n741440/n741547/c1013967/content.html)（`cn_02_005`）于1980年9月10日通过并公布，依第18条当日施行。[固定文本](../../../corpus/national/cn_02_005/source.json)和[模型](../../../CnLaw/Semantics/Constitutional/PublicOffice/NationalityAtBirth.lean)采用该版第4至6条各第1款。第17条保留公布前已取得或已丧失中国国籍的效力，适用日期须另核。

孩子出生在外国，父母中仅一人为中国公民，该人在孩子出生时已定居外国。如果孩子出生时即具有外国国籍，第5条但书明确排除中国国籍。如果孩子到次日才取得外国国籍，出生时仍按第5条前段判断。后来是否丧失中国国籍需要另查。

| 条款 | 出生时要核实什么 | 定理 |
| --- | --- | --- |
| 第4条第1款 | 国内出生时，第4条或第6条任一成立即具有中国国籍，且只有这两条路径。第5条但书不介入。 | `domestic_iff` |
| 第4条第1款 | 分别核对两条国内依据。第4条要求在中国出生且至少一名家长为中国公民。第6条另查父母身份和在华定居。 | `domestic_sources` |
| 第4条第1款 | 合读第4至6条，给出某一结论当且仅当所有备选情形都得出该结论。 | `consensus_iff` |
| 第5条第1款 | 单独核对第5条。在中国出生时该条不适用，在外国出生时该条与三条合读结果一致。 | `overseas_scope` |
| 第5条第1款 | 在外国出生且至少一名家长为中国公民，只要中方定居条件不成立或孩子出生时尚无外国国籍，就具有中国国籍。这也穷尽了国外出生的肯定情形。 | `overseas_iff` |
| 第5条第1款 | 明文排除须且只须孩子在外国出生、至少一名家长为中国公民且中方定居外国的条件成立、孩子出生时即有外国国籍。 | `exclusion_iff` |
| 第5条第1款 | 在外国出生，仅一名家长为中国公民且只有该方定居状况待核。当且仅当孩子出生即有外国国籍时，两种情形结论不同。 | `settlement_pending` |
| 第5条第1款 | 合读第4至6条，当且仅当有备选情形与首个情形的结论不同，结果待核。 | `pending_iff` |
| 第6条第1款 | 父母无国籍或国籍不明，两类都要求父母定居中国且本人在中国出生。 | `settlement_boundary` |
| 第6条第1款 | 合读三条，只有父母均非中国公民且第6条也不成立时才无结论，反之亦然。 | `no_rule_iff` |

把 `⟨false, .oneChinese true, .atBirth⟩` 的出生地改为中国，其他事实不变，`overseas.expected` 返回 `.noRule`，`atBirth.expected` 依第4条返回 `.chinese`。

复现取得时点的算例时，比较 `atBirth.expected ⟨false, .oneChinese true, .atBirth⟩` 与末项改成 `.laterOnly` 的输出，依次为 `.excludedByProviso` 和 `.chinese`。首项表示是否在中国出生。若定居待查，向 `consensus.expected` 传入第一种情形及其余所有可能组合。出生即有外国国籍时，定居与否会改变结论，返回 `none`。三条均未命中则单独记作 `.noRule`，不能据此认定无中国国籍。

父母身份按条文整体归类。材料欠缺不能直接填作国籍不明。双方中国籍而定居情况不同、父母身份混合时的归类，以及外国法上的取得时点均由外部核定。备选组合的完整性须由使用者保证。模型不处理特别行政区专门规范、申请手续、证件签发或救济。三项原文投影分别核对本人、具有中国国籍、出生时、各项前提及第5条例外。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_005 --articles 4 5 6` 查看记录。运行 `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Constitutional.PublicOffice.NationalityAtBirth` 复核投影。
