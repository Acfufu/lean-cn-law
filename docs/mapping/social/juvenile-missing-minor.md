## 未成年人离家后，收留人何时报警，接报方应护送到哪里？

[《中华人民共和国预防未成年人犯罪法》](https://wb.flk.npc.gov.cn/flfg/PDF/9dd139bb19f64da1834dec8180fa653c.pdf)第35、36条，2020-12-26 修订，依第68条自 2021-06-01 施行（`cn_06_013`）。模块与命名空间均为 `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor`。

以同一名已确认未成年人离家被收留为例。先核主体身份，再查收留人能否联系监护人和学校。两方均无法联系，收留人应及时报警。另查处置方是否接报。接报后若处置方已联系到两方，仍须保护、通知，必要时护送返回住所或学校。

确认无适用学校才填 `none`。联系情况待核填 `some .undetermined`，一次未接通不能直接认定无法联系。寄宿关系另核。模型输出义务是否触发，履行、必要性、及时性、实际安全和救济另核。两条未规定数字时限。

| 条款 | 核验问题 | 定理 |
| --- | --- | --- |
| [第35条第1款](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L192) | 监护人及所在寄宿制学校及时查找。向公安机关报告另需必要性。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.search_exact` |
| [第35条第1款](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L201) | 已离家，有原因，未夜不归宿。仅当前项受“无故”修饰时，查找仍触发。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.scope_difference` |
| [第35条第2款](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L208) | 比较所有适用对象均无法联系与任一对象无法联系。确认无学校时只看监护人。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.contact_exact` |
| [第35条第2款](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L219) | 收留人应及时联系监护人和所在学校。无法联系触发及时报警，不附加第一款条件。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.host_exact` |
| [第35条第2款](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L227) | 学校无法联系，监护人待核。两种口径下报警分别待核、成立。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.partial_contact` |
| [第36条](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L234) | 公安机关、公共场所管理机构等发现或接报后应及时采取有效保护措施并通知监护人及所在寄宿制学校。必要时护送返回住所、学校。失联则护送到救助保护机构接受救助。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.response_exact` |
| [第36条](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L244) | 仅流落街头，接报足以触发保护。两方失联即使无需返送也须护送救助。第35条两款均不触发。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.street_report` |
| [第36条](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L257) | 收留人须报警不证明实际接报。机关联系成功时，收留人的失联结果不触发机关护送救助。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.fresh_contacts` |
| [第36条](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L265) | 发现后联系到监护人，但普通学校失联。通知不及普通学校，护送判断仍涉及学校。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.destination_split` |
| [第36条](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L275) | 救助优先假设下，一旦应护送救助，即排除同时返送。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.relief_excludes_priority_return` |
| [第36条](../../../CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean#L285) | 学校联系待核可能使两种去向均待核，不能取消保护。 | `CnLaw.Semantics.Social.JuvenileEducation.MissingMinor.pending_destination` |

第35条第一款的“无故”可在模型中分别作用于两项事由（`both`）或仅夜不归宿（`overnightOnly`）。第二款的“无法取得联系”分别按全部适用对象失联（`allFailed`）和至少一方失联（`anyFailed`）测试。第36条按处置方自己的联系结果另测。每组参数用于比较同一措辞的读法，法条未明列这些选项。并列查看 `returnCondition` 和 `escortToRelief`，仅 `returnIfReliefFirst` 假设救助优先，未默认采纳任一解释。合入工作树后可运行

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_06_013 --articles 35 36 --file CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean
lake env lean CnLaw/Semantics/Social/JuvenileEducation/MissingMinor.lean
```
