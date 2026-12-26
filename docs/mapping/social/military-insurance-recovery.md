## 军人保险基金支出违规，谁能责令限期退回？

[《中华人民共和国军人保险法》](https://www.nhsa.gov.cn/art/2012/4/27/art_104_6421.html) · `cn_06_021` · 2012-04-27 通过 · 2012-07-01 施行 · 2026-12-26 核对

模块 `CnLaw.Semantics.Social.MilitaryInsurance.Recovery` · 命名空间 `CnLaw.Semantics.MilitaryInsurance.Recovery`

一笔军人保险基金支出被确认扩大了规定范围。此时已违反第37条。如果贪污和侵占已排除，挪用尚待核实，第46条退回命令仍未定。若再排除挪用，仅凭扩大范围不能依第46条责令退回。

| 条款 | 审查与结果 | 定理 |
| --- | --- | --- |
| 第37条第1款 | 逐项核对专款专用、项目、范围和标准。任何单位或个人均不得贪污、侵占、挪用、变更项目、扩大范围或改变标准。任一要求不满足或任一禁行成立即违反。 | `breach_iff`, `clear_iff` |
| 第46条第1款 | 贪污、侵占、挪用基金任一成立，军队后勤（联勤）机关责令限期退回。直接负责的主管人员和其他直接责任人员分别列入依法处分范围。 | `fund_scope`, `return_implies_breach`, `expansion_alone`, `pending_diversion` |
| 第47条第1款 | 欺诈、伪造证明材料等手段须关联同一笔实际骗取的待遇。军队后勤（联勤）机关和社会保险行政部门责令限期退回，并依法给予处分。两条可分别命中。 | `benefit_scope`, `benefit_return_iff`, `no_receipt`, `concurrent_returns` |
| 第48条第1款 | 同一行为违反本法又构成犯罪才依法追究刑事责任。退回命令不能补足犯罪认定。 | `criminal_scope`, `criminal_iff`, `unresolved_crime` |

`breach.expected` 查询支出违规，`fund.expected`、`benefits.expected` 和 `criminal.expected` 按条查询后果。否定仅排除该条依据。若确认未取得待遇，即使提交了伪造材料，也不触发本模型的第47条。其他手段须另核是否属于“等”及其骗取联系。处分对象的个人责任、处分种类、两机关如何分工、期限天数、金额、竞合处理及犯罪构成均由外部核定。第44条举报投诉和第45条经办机构责任另查。

[国家税务总局法规库](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193024/content.html)标示全文有效。第37条按原文前后两段引句分别投影，第46、47条命令机关取自完整原文，抽取的事项字段未单列机关。可在仓库根目录复查原文与叶模块。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_021 --articles 37,46,47,48
lake env lean CnLaw/Semantics/Social/MilitaryInsurance/Recovery.lean
```
