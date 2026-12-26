---

## 《中华人民共和国高等教育法》设立大学与独立设置的学院，两个主要学科门类够吗？

模块 `CnLaw.Semantics.Administrative.HigherEducation.FoundingConditions` · 命名空间 `CnLaw.Semantics.HigherEducation.FoundingConditions`

[第24至26条原文](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html)（`cn_04_035`，[第二次修正公布施行](https://hbj.nea.gov.cn/xxgk/fdzdgknr/hbjgfl/flwj/202311/t20231105_196016.html) 2018-12-29，2026-12-26 核对）。

假设其他要求均满足，两门类都属国家规定且列为主要学科。拟设大学还差一个门类。独立设置的学院在这三条下没有该数量要求。若科研力量明确不足，二者均不符合，即使尚未查清门类数也一样。

| 条款 | 审查内容与边界 | 公开定理 |
|---|---|---|
| 第24条 | 国家高等教育发展规划、国家利益和社会公共利益均须符合。任何高校都不能用前两项补足第三项。 | `public_interest_required` |
| 第25条第1、2款 | 所有高校另查教育法规定的基本条件。大学与独立设置的学院另查是否具有较强的教学和科研力量、较高的教学和科研水平及相应规模，能否实施本科及本科以上教育。 | `school_requirements`, `missing_research_strength` |
| 第25条第2款 | 仅大学加查门类数。少于三不符，三和四均过此项。按相同证据比较，已知数量时两类结果不同当且仅当少于三且学院路径未被否定。 | `inclusive_minimum`, `too_few`, `two_three_four`, `university_vs_college`, `classification_matters` |
| 第25条第2款 | 数量待核时，若其余要求有一项不符则大学路径否定，否则待核。 | `unknown_count` |
| 第25条第2、3款 | 高校具体标准由国务院制定。其他高等教育机构由国务院授权的有关部门或省级人民政府根据国务院规定的原则制定。 | `standard_routes` |
| 第26条 | 逐项核对名称与层次、类型、所设学科类别、规模、教学和科研水平是否相应。恰满三个门类且其余均满足时，科研水平与名称是否相应决定结果。 | `naming_at_threshold` |

复现时在导入本模块并打开上述命名空间后运行 `#eval review.expected .university (fun _ => .established) (some 2)`，得到 `.negated`。改为 `.independentCollege` 得到 `.established`。类别待认定时分别运行候选路径。数量按不同门类计，同门类多个专业只计一次，缺证传 `none`。证据函数按每项外部认定返回三态，任一否定优先，全部确证才通过，其余待核。

`standard.expected` 单独核对标准制定权限。省级政府包括省、自治区和直辖市人民政府。机关归类（含部门授权）待核用 `none`，已排除法列主体用 `some .outside`。其他机构路径如明确违反国务院原则，机关待核仍否定。模型不判定具体标准、名称或能力的实际认定，不推出许可、拒绝或救济结论。第27至30条见[申请和审批](higher-education-establishment.md)。

按第68条，只有已确认为高校且不属大学或独立设置的学院时，才用 `otherSchool`，例如高等专科学校。其他高等教育机构和经批准承担研究生教育任务的科学研究机构应另按第68条第3款核对高校规定的适用及专门适用例外。
