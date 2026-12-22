## 医疗机构药事管理中的验收、拒配和制剂许可

模块 `CnLaw.Semantics.Administrative.DrugAdministration.InstitutionalPharmacy`，命名空间 `CnLaw.Semantics.DrugAdministration.InstitutionalPharmacy`。

[《中华人民共和国药品管理法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html)（`cn_04_007`）于 2019-08-26 修订公布，2019-12-01 施行。[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列至 2019 年修订。2026-12-19 检索目录截止日 2026-08-28 以后的修法决定，未见本法新版通过。所引分句逐字核对市场监管总局文本，与固定镜像 `lexifina/china-law@8cfb75cf/法律/药品管理法` 一致。

每次核对同一主体、同一事项。主体或场景不符、未核实，个案判断均待核。同一事实证据矛盾按未知输入。各项制度的书面制定和相应程序的实际落实分别取证。

| 条款 | 条件与判断边界 | 证明 |
| --- | --- | --- |
| 69(1) | 医疗机构配备依法认定资格的药师或其他合资格药学技术人员，任一类已配备即满足人员要求，两类均否才判不满足。不判断实际履职或直接从业禁令。 | `pharmacy_staffing_routes` |
| 70(1) | 医疗机构购进药品时须建立并落实进货检查验收制度，验明合格证明和其他标识。缺一项即未全部履行。另核不符合规定要求的事实，成立则不得购进和使用。漏验而符合性未知时，禁令待核。 | `pharmacy_intake_checks`、`pharmacy_intake_bar` |
| 71(1) | 场所、设备、仓储设施、卫生环境都须适配所用药品。另查保管制度的制定和执行。即使四项适配，只有书面制度而未执行仍不满足制度要求。未评估具体防护措施和质量结果。 | `pharmacy_setting_fit`、`pharmacy_storage_both` |
| 72(1) | 分别检查医师处方和用药医嘱。文书存在即有适宜性审核义务，已审则没有漏审。存在未知但已审时义务待核、漏审为否。文书不存在却报已审，两项都待核。不评审核质量、其他用药原则或第 2 款转致。 | `pharmacy_review_present`、`pharmacy_review_missing` |
| 73(1) | 依法经过资格认定的药师或其他药学技术人员遇配伍禁忌或超剂量，应拒配。对原有风险处方，另查必要性及拟再调配前处方医师更正或重新签字。超剂量已知且已重新签字，必要性未知时仍须初次拒配，后续条件待核。未评一般核对和擅改代用。 | `pharmacy_initial_refusal`、`pharmacy_later_route`、`pharmacy_signature_alone` |
| 74(1) | 医疗机构自行配制须获所在地省级药监部门批准并持有有效医疗机构制剂许可证。已批准但无证仍禁止配制。单查无证条件与综合判断分开。同一许可确未批准却报有效持证，综合判断的许可条件与禁令均待核。不处理第 2 款有效期、复审发证。 | `pharmacy_absence_test`、`pharmacy_permit_matrix` |
| 72(1)、74(1) | 审核或自行配制的主体、场景不符或待核，两项输出均未决。 | `pharmacy_outside_scope` |

第 73 条后续条件不成立不能用来禁止普通处方，成立也不能推出安全可调配。[《处方管理办法》](https://www.nhc.gov.cn/wjw/c100221/202201/6a4ee53e4a3a407fbd9f520e1e2662c5/files/%E5%A4%84%E6%96%B9%E7%AE%A1%E7%90%86%E5%8A%9E%E6%B3%95.pdf#page=14)第 36 条另要求药师发现严重不合理用药或者用药错误时拒绝调剂。该办法依第 63 条自 2007-05-01 施行，仅作衔接说明。本专题不推定处罚或立法缺陷。
