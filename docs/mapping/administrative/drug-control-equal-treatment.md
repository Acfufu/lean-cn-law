## 戒毒人员遭受歧视，损失未明时能否责令改正？

[《中华人民共和国禁毒法》第52、70条](https://xz.spb.gov.cn/xzyzglj/c100065/c100066/202306/18b41a8d9a364a7f95e8ca43b44051d6.shtml)（`cn_04_051`）于 2007-12-29 通过并公布，第71条规定自 2008-06-01 施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=14)列为 2007 年通过的文本。按固定全文版别 2007-12-29 核对。

有关单位的工作人员在就业中歧视戒毒人员，身份、事项和歧视均已查明。即使当事人的损失尚待查明，第70条的责令改正事由也已具备。若确认没有损失，或损失与该歧视无因果关系，本条赔偿条件不成立。确认歧视造成损失时，两项后果并存。模型不要求当事人先取得改正决定。

模块 `CnLaw/Semantics/Administrative/DrugControl/EqualTreatment.lean`，命名空间 `CnLaw.Semantics.DrugControl.EqualTreatment`。

| 条款和原文记录 | 输入与判断 | 证明 |
|---|---|---|
| 第52条第1款第1句 `protectionRecord`、`protectionTerms` | `protectedClaim` 核戒毒人员身份。入学、就业、享受社会保障直接纳入。其他事项保留“等方面”的外部认定。 | `scope_exact` |
| 第52条第1款第2句 `assistanceRecord`、`assistanceTerms` | `assistance` 对有关部门、组织和人员依次输出义务与缺失。有义务时，确认缺少任一项即有缺失。义务不适用或两项均已履行时排除缺失，其余待核。 | `assistance_test`、`assistance_negated` |
| 第70条第1款前段 `remediesRecord`、`remedyTerms` | `correctionGround` 核有关单位或其工作人员及歧视事实。`listedOrder` 另核教育行政部门、劳动行政部门是否列名。仅欠缺帮助且已排除歧视时不触发本条。 | `correction_test`、`named_orders`、`omission_alone` |
| 同款后段，沿用整款记录 | `remedies` 并列输出改正与赔偿。损失和归因分开核实。 | `compensation_test`、`compensation_pending`、`causation_pending` |

改正事由成立后，损失与归因至少一项待核且两项均未被排除，赔偿才处于待核状态。每条记录分别核对明列清单及其所在语句的要件。删去“等”、将“和帮助”改成“或帮助”、删去造成损失的条件，都会改变原意，三个分段投影分别检验这些改动。

复现时在仓库根目录运行 `lake env lean CnLaw/Semantics/Administrative/DrugControl/EqualTreatment.lean`。末尾第一个例子固定就业歧视，损失和归因均待核时，改正事由成立，赔偿待核。随后分别改变损失或归因。第二个例子切换入学、未明列事项和社会保障，并检查帮助履行及主体范围。运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_051 --articles 52 70` 可核对两条各一款的三条抽取记录。

未明事实选 `undetermined`。歧视认定、必要程度、主体关联、损失及归因均需外部证据。机关列名不决定个案分工或是否共同执法。赔偿主体间如何分担、金额、实现程序及其他法律依据均留待另核。
