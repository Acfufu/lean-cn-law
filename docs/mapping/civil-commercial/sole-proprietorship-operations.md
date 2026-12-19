## 个人独资企业经营手续与职工权益

模块 `CnLaw.Semantics.CivilCommercial.SoleProprietorship.Operations`，命名空间 `CnLaw.Semantics.SoleProprietorship.Operations`。[查看模型](../../../CnLaw/Semantics/CivilCommercial/SoleProprietorship/Operations.lean)。

[《中华人民共和国个人独资企业法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_519614134f3c4afa9d7cd373b5491fdb.html)（`cn_03_014`）于 1999-08-30 通过，2000-01-01 施行。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为制定版。[2026-11-06 修改决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。截至 2026-12-18，未检出此后修正或废止本法的决定。

本专题所引市场监管总局正文与固定镜像 `lexifina/china-law@8cfb75cf/法律/个人独资企业法` 一致。第 21 条两者均作“会计帐簿”，[司法部文本](https://xzfy.moj.gov.cn/c/2021-01-06/487712.shtml)作“会计账簿”，均指会计账簿。

| 条款 | 改变哪些事实会改变结果 | 定理 |
|---|---|---|
| 第13条第2款 | 投资人尚未领取企业执照时以企业名义经营，触发禁令。投资人身份未确认时未决。 | `investor_prelicence_iff` · `prelicence_actor_unconfirmed` |
| 第14条第1款 | 投资人或其委托的代理人向分支所在地登记机关申请并领照，手续才齐备。两种资格均未确认时未决。 | `branch_steps_iff` · `branch_applicant_unconfirmed` |
| 第14条第2款 | 核准登记后须向隶属企业的登记机关报送登记情况。核准未确认时不判断备案履行。 | `branch_filing_sequence` · `branch_filing_without_approval` |
| 第14条第3款 | 已查明是该分支机构的民事责任，由设立它的企业承担。即使备案报错机关，这一归属仍成立。 | `branch_bearer_basis` · `branch_misdirected_filing` |
| 第21条 | 依法设帐和核算缺一不可。至少一项未定且无一项被否定时，整体未定。 | `proprietor_accounts_complete` · `proprietor_accounts_pending` |
| 第22条 | 确认招用后并核依法签约、劳动安全、按时和足额发薪。招用未确认时未决。 | `proprietor_employee_complete` · `proprietor_hiring_unconfirmed` |
| 第22条 | 即使合同和安全均已核实，迟付或少付任一项就足以否定全部履行。 | `proprietor_pay_deficiency` |
| 第23条 | 职工身份和缴费情况不影响企业参保判断。确认职工身份后，参保和缴费任一项被否定，合并结果即为否定；两项均成立才肯定，其余待核。身份未确认时合并判断未定。 | `proprietor_insurance_participation` · `proprietor_insurance_confirmed_both` · `proprietor_insurance_complete` · `proprietor_insurance_scope` |
| 第22–23条 | 即使第22条全部履行且企业参保，已知未缴费与缴费未核实仍分别得到否定和未定。 | `proprietor_payroll_without_contribution` |
| 第24条 | 申请贷款和取得土地使用权各自只核对其依法条件，不受其他权利的两项法源影响。其他权利除满足适用条件外，须有法律或行政法规依据。若法律依据未定且行政法规依据被否定，条件满足时该项仍未定。 | `proprietor_named_rights_independent` · `proprietor_other_right_basis` · `proprietor_rights_pending_source` |

每次核对同一企业及相关分支机构或职工。单项证据冲突未解时输入未定。组合条件未全部满足不能直接推出处罚。发薪日、应发额、缴费规则和权利适用条件由外部核定。模型不判断是否获贷或已取得土地使用权。

第 13 条第 2 款核对企业领照，与分支机构登记分开。未计算成立日期，未重复第 19、20 条的事务管理规则。未据此认定解释分歧或立法缺陷。
