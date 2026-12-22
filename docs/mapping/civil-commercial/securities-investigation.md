## 证券监管调查中的拒绝权、公开义务与案件移送

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesInvestigation.InspectionAndReferral`，命名空间 `CnLaw.Semantics.SecuritiesInvestigation.InspectionAndReferral`。

[《中华人民共和国证券法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)（`cn_03_013`）2019-12-28 修订公布，2020-03-01 施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?body=&navbarId=3&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效。2026-12-19 核对下列引句，与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。检索未见 2026-08-28 后通过的新修订或废止决定。

监管机构指国务院证券监督管理机构。逐次核对同一事项，主体不符、身份未明或输入矛盾时，调用方将适用范围标为否或未定，个案判断均返回未定。客观手续单独计算。单项缺证保留未定，除非其他事实足以决定结果。否定仅排除所查路径。

| 条.款 | 条件与后果 | 定理 |
| --- | --- | --- |
| 171.2 | 监管机构已决定中止或终止调查，任一决定即触发按规定公开相关信息的义务。仅申请不能证明已决定。 | `securities_decision_publicity` |
| 172.1 | 0、1 人不足，2、3 人均满足人数要求。人数未知时，材料明确欠缺仍足以拒绝，材料齐全则待核。 | `securities_formalities_status`, `securities_standalone_status`, `securities_staff_levels` |
| 172.1 | 被检查、调查的单位或个人可因人数不足或出示手续不全拒绝。两项均合格才排除本条理由。 | `securities_refusal_ground` |
| 173.1 | 其余依法履职条件成立且第172条手续齐全，才据此要求不得拒绝。足员且已出示其他执法文书，未示证件时，两种读法使拒绝权与不得拒绝的判断同时反转。 | `securities_no_refusal_status`, `securities_document_readings` |
| 174.2 | 对已作出的决定，既依据调查结果又针对证券违法行为作出处罚，才触发这项公开义务。仅有调查结果不足。 | `securities_penalty_publicity` |
| 175.2 | 依法履职时，监督检查或调查任一正在进行，有关部门即应配合。另核部门身份，不套用被调查人的身份。 | `securities_department_duty` |
| 177.2 | 向境外提供证券业务相关文件资料，缺监管机构或国务院有关主管部门任一方同意，即不得擅自提供。一方同意、另一方待核时仍待核。 | `securities_overseas_consent`, `securities_overseas_pending` |
| 178.1 | 监管机构依法履职中发现证券违法涉嫌犯罪，移送司法机关。发现公职人员涉嫌职务违法或职务犯罪，移送监察机关。两项条件可同时成立，公职身份待核不妨碍判断前项。 | `securities_judicial_referral`, `securities_supervisory_referral`, `securities_concurrent_grounds` |

第172条的“其他执法文书”与通知书同属文书，按同类替代读法仍须出示合法证件。若把“或者”前的证件和通知书视为一组，其他文书就可单独满足出示条件。后一读法仅作句法对照。[《中华人民共和国行政处罚法》第55条](https://zjzd.stats.gov.cn/tjfz/flfg/art/2022/art_fa8953bdc2d74de883f0a19469ae592a.html)在其适用范围内独立要求出示执法证件，支持前一读法。其他场景的适用依据待法学复核，未据此认定立法缺陷。

第173条只查拒绝，不判断阻碍或隐瞒。第177条仅查第2款后句，双方同意不代表取得全部出境许可。第178条不决定移送顺序、次数或罪责。未推断任何义务已履行。独立的原文与规则对照待核。
