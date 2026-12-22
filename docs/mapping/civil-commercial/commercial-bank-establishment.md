## 商业银行设立条件、申请材料与领证登记

模块 `CnLaw.Semantics.CivilCommercial.CommercialBank.Establishment`，命名空间 `CnLaw.Semantics.CommercialBank.Establishment`。

[《中华人民共和国商业银行法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html)（cn_03_008）于2015-08-29第二次修正并公布，[修改决定](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=7111)自2015-10-01施行。[2026-08-28目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)仍列该版。截至2026-12-19检索，未见此后通过的修废决定，[2026-11-06修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。所引片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/商业银行法` 一致。市场监管总局网页第12、14、15条列项前用半角冒号，镜像用全角，引文止于冒号前。

| 条款 | 判断与边界 | 证明 |
| --- | --- | --- |
| 第11条第2款 | 未经相应批准经营商业银行业务，单位和个人均可命中禁令。名称使用“银行”字样只查单位。个人或类别未明时，名称判断待核。 | `bankEntry_bans`、`bankEntry_name_scope` |
| 第12条第1款第1至5项、第2款 | 按整项核章程、资本、人员、组织与制度、场所与设施，另核其他审慎性条件。前五项满足时，最后一项待核则整体待核。 | `bankEntry_prerequisites`、`bankEntry_unmet`、`bankEntry_prudence` |
| 第13条第1、2款 | 全国性、城市、农村商业银行的法定底线依次为10亿元、1亿元、5000万元。调整可等于底线。适用额不明或低于底线时，仍可判明法定不足或未实缴，其余待核。 | `bankEntry_floors`、`bankEntry_capital_exact`、`bankEntry_capital_missing`、`bankEntry_capital_edges` |
| 第14条第1款第1至3项 | 申请书须载明名称、所在地、注册资本、业务范围等。另查可行性研究报告和监管机构规定的其他材料。确认无额外要求才可按无须补交处理。 | `bankEntry_initial_complete`、`bankEntry_initial_missing`、`bankEntry_initial_open` |
| 第15条第1款引句及第5项 | 审查认定符合第14条后须填正式申请表。逐个股东核资信证明和有关资料，持有注册资本达到5%即计入。缺数、总额为零或持有额超过总额时比例待核。 | `bankEntry_share_result`、`bankEntry_share_invalid`、`bankEntry_share_missing`、`bankEntry_share_edges` |
| 第16条第1款及第11条第1款 | 设立批准触发发证义务。完整路径还须由批准机关发证、凭该证向工商行政管理部门登记并领照。未凭该证登记，即使已领照也不能确认按此路径完成。 | `bankEntry_licensing_path`、`bankEntry_approval_insufficient` |

金额用分。全额实缴时，比合法适用额少1分不达标，恰好相等或多1分达标。注册资本为20n分（n为正整数）时，持有n−1、n、n+1分依次低于、达到、超过5%。必要条件中一项明确不满足即判不足，其余情形只要仍有待核项就保留未定。

申请人身份、主管机关、调整依据、各整项内部是否合规、步骤先后和证件同一性均须外核。材料自查不能替代审查认定。明确尚未通过审查时，两项正式申请义务均未触发。未核其他正式材料，不推断应予批准或程序异常的法律效力。
