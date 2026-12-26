---

## 警告期间能否晋档，撤职时只降薪够吗？

[《中华人民共和国公职人员政务处分法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ab57f6e13fa04bb0be9401980ae52af5.html)（`cn_02_046`）2020-06-20 通过，依第68条自 2020-07-01 施行。[全国人大现行有效法律目录第46项](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=6)列为2020年通过本。2026-12-26 核对第19至21条各唯一款，与仓库固定文本一致。

模块 `CnLaw.Semantics.Constitutional.PublicOffice.SanctionPromotion` · 命名空间 `CnLaw.Semantics.PublicOffice.SanctionPromotion`

公办医院一名已核实属于第20条的管理人员受警告，决定作出后已满五个日历月。此时第20条禁止晋升职称，警告却不在限制薪酬待遇等级晋升的四种处分之中。同一时点若改为记过，两项晋升都受限。若记过决定已确认，已满月数却不明，晋档限制仍待核。警告满六个月时，期内禁令不再命中。能否实际晋升仍须另核。

| 条款及投影 | 期内禁止晋升的项目 | 被撤职时须同时落实的降低要求 | 定理 |
|---|---|---|---|
| 第19条第1款 `art19`，公务员及参公人员 | 职务、职级、衔级、级别。另限工资档次 | 按规定降低前四项，同时降低工资和待遇 | `wage_step_iff`、`civil_execution` |
| 第20条第1款 `art20`，法律、法规授权或者受国家机关依法委托管理公共事务的组织中从事公务者，以及所列公办单位管理人员 | 职务、岗位、职员等级、职称。另限薪酬待遇等级 | 职务、岗位或职员等级中至少一项，同时降低薪酬待遇 | `institution_execution` |
| 第21条第1款 `art21`，国企管理人员 | 职务、岗位等级、职称。另限薪酬待遇等级 | 职务或岗位等级中至少一项，同时降低薪酬待遇 | `enterprise_execution`、`enterprise_shortfall` |
| 第19至21条 | 主体和决定已确认，月数未知时，四种处分的晋档限制待核，警告和开除不命中本项 | 此处只核晋档 | `unknown_months_pay` |
| 第19至21条 | 职务晋升受处分期限限制，月数不明时可能待核 | 只有撤职才触发本组降低要求 | `office_boundary`、`uncertain_term`、`removal_only` |
| 第19至21条 | 逐项按人员范围和处分种类判断期内禁令 | 结合义务是否触发和各项同时降低的证据，区分确定缺项、排除缺项和待核 | `promotion_status`、`shortfall_status` |

三行的“另限”均只适用于记过、记大过、降级、撤职。每条依次以 `CareerProjection`、`PayProjection`、`CutsProjection` 为后缀，核对一般禁令、其中的晋档禁令和撤职义务。后两段承接本条主体。撤职义务随决定产生，不能因已过处分期而略去原执行情况。国企只降薪且确认两个人事项均未降，构成组合缺项。若两项和同步性都待核，缺项结论也待核。满足“或者”的最低要求不证明另行多降有依据。

各条的 `SubjectMapping` 用该条完整主体原文标记适用范围，个人是否属于该范围须另核。沿用[处分种类与解除](public-office-sanction-choices.md)第8条单项期间，从作出日算完整日历月，警告、记过、记大过、降级和撤职分别严格小于6、12、18、24、24个月。开除无该期间。身份、决定和执行事实可未定，月数未知用 `none`。处分种类或身份有多个候选时分别计算，结论有别时保留分支。第19条各项是否适用及按规定降低的事实须逐项核实。模型不决定降幅、合并期间、第26条解除、第60条纠错恢复或第67条过渡适用。

在已构建依赖的仓库根目录复现原文分段、定理和文末反例。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_046 --articles 19 20 21
lake env lean CnLaw/Semantics/Constitutional/PublicOffice/SanctionPromotion.lean
```
