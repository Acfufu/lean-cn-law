## 海南全岛封关后还能制定过渡办法吗？港法规备案能代替批准吗？

模块 `CnLaw.Semantics.Economic.HainanFreeTradePort.Rulemaking`，命名空间 `CnLaw.Semantics.HainanFreeTradePort.Rulemaking`。

[《中华人民共和国海南自由贸易港法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5249174/content.html)（cn_05_062）由[主席令第八十五号](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=C6984A0FB6DD11A3E0533A0820C637C1)于2021年6月10日公布。第57条规定当日施行。[海南省政府封关通告第一项](https://www.sanya.gov.cn/sanyasite/hnzmghnzc/202512/18b3b4bb85e148de9884afce93cadb9e.shtml)确定2025年12月18日起全岛封关。

假设有权机关在职责范围内，依本法原则就本法规定事项制定推动建港的过渡性具体办法。2025年12月17日符合第56条的时间条件，次日起不能再凭这一条制定。封关当天，省人大或其常委会仍可就符合第10条第1款条件的事项制定港法规。若法规涉及依法须由全国人大及其常委会制定法律的事项，即使已向两机关备案，只有国务院批准仍未满足第3款对该事项的要求。

| 条款 | 逐款判断 | 定理 |
| --- | --- | --- |
| 第10条第1款 | 核对省人大或其常委会、本法依据、建设具体情况和实际需要、宪法规定及法律和行政法规基本原则、贸易投资及相关管理事项、港内实施。满足时有权选择是否制定。 | `regulation_conditions` |
| 第10条第2款 | 向全国人大常委会和国务院均报备。变通法律或行政法规任一成立，须说明情况和理由。缺理由且变通与否待核时，双报齐备也只得待核。 | `filing_conditions`、`filing_one_missing` |
| 第10条第3款 | 法律事项查全国人大常委会，行政法规事项查国务院。批准须先于所查生效时点。两类都涉及就逐类核对。 | `approval_conditions`、`filing_cannot_replace_approval` |
| 第56条 | 主体限国务院及其有关部门和海南省，另核职责、原则、事项、措施性质和目的。施行当天核对行为先后，封关日排除。日期缺失时，其他条件有一项确定不符即排除，否则待核。 | `transition_conditions`、`transition_missing_date`、`closure_separates_powers` |
| 第57条 | 公布日计入施行期间。 | `commencement_boundary` |

`filing.expected` 和 `approval.expected` 分别接收按机关索引的报送和事前批准证据。外部核定变通、保留事项、权限分工与记录是否覆盖相关内容。输出仅回答相应条件是否满足，未触发批准要求也可通过该项检查。未推断法规最终效力、分割生效、备案期限、救济或既有办法失效。

在仓库根目录复现逐款文本预检及文末算例。日期须为已核公历 YYYYMMDD，未知用 `none`。五款原文见 `corpus/national/cn_05_062/articles`。预检结果仍须经 NormVerify 正式核验。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_062 --articles 10 56 57
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_062 --articles 10 56 57 --file CnLaw/Semantics/Economic/HainanFreeTradePort/Rulemaking.lean
lake env lean CnLaw/Semantics/Economic/HainanFreeTradePort/Rulemaking.lean
```
