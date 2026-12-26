---

## 信托文件允许受托人同信托交易，价格不公平造成损失，还要赔偿吗？

模块 `CnLaw.Semantics.CivilCommercial.Trust.ConflictedTransactions`，命名空间 `CnLaw.Semantics.Trust.ConflictedTransactions`

[《中华人民共和国信托法》](https://www.shanghai.gov.cn/nw4198/20200813/0001-4198_206.html)第26至28条，2001-04-28通过并公布，依第74条自2001-10-01施行。2026-12-26核对[全国人大目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8)与固定版 cn_03_016。仅处理该版。

受托人用固有财产向信托出售资产。文件允许本次交易，委托人和受益人均未同意。已查明交易价格不公平且交易造成信托财产损失。若公平市价约束文件和同意两条路径，第28条第2款的赔偿依据成立。若只约束同意路径，文件本身足以排除本条禁令。模型并列两种句法读法，留待法学复核。若文件未另作规定，两种读法均不能仅靠同意豁免不公平交易。

| 条款 | 原文投影和可复核的判断 | 定理 |
| --- | --- | --- |
| 26第1、2款 | `privateUse`、`allocation`。已利用信托财产谋私但未获利仍可违反禁止，逐项归入实际所得。依法取得报酬只排除同一项。 | `art26_gain` |
| 27唯一款三段 | `conversion`、`restoration`、`conversionLoss`。转为固有财产即须恢复，损失待查时赔偿待定。造成损失时两项义务并存。 | `art27_cumulative` |
| 28第1款 | `restrictedDeal`。固有与信托财产交易或不同委托人的信托财产相互交易。同意路径接受委托人或受益人的有效同意。`priceScopes` 的两种读法共用同一例外原文。明确否定违规须排除两类交易，或确认相应读法下的例外成立。 | `art28_both`、`art28_consent`、`art28_noViolation` |
| 28第2款 | `dealLoss`。违规与所致损失缺一不可。两读法得出相反确定结论恰在交易属于禁止类型、文件另有规定、市价不公平、损失因果均查实之时。只限制同意路径不会新增赔偿。 | `art28_causation`、`art28_opposite`、`art28_direction` |
| 28两款及26第2款 | 受益人同意且市价待查可能使赔偿待定。委托人同意且价格公平时，即使交易禁令排除，另查实的违规私利仍归入。 | `art28_pricePending`、`art28_independentGain` |

在仓库根目录执行 `lake env lean CnLaw/Semantics/CivilCommercial/Trust/ConflictedTransactions.lean` 复核证明及末尾算例。首例交易可将 `Deal` 按字段顺序填为成立、否定、成立、否定、否定、否定，向 `damages.expected` 分别传入 `.bothRoutes` 和 `.consentOnly`，损失填成立。损失改为否定则两者均否定。若损失仍成立，仅将市价改为待查，则前一读法下赔偿待定，后一读法下第28条第2款的赔偿依据不成立。

每次只查同一事项，区分两种行为各自造成的损失。另核当事人身份、同意效力、文件含义、市场定价、所得及因果。仅信托不同不足以认定委托人不同。证据待查填 `.undetermined`。不推断交易效力、赔偿数额、重复受偿、受益人诉权或其他请求权。
