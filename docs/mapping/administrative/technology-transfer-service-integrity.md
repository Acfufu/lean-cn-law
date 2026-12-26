## 科技中介提供虚假证明或泄密，是否就要罚款、吊销营业执照？

模块 `CnLaw.Semantics.Administrative.TechnologyTransfer.ServiceIntegrity`，命名空间 `CnLaw.Semantics.TechnologyTransfer.ServiceIntegrity`。

[科技部所载《中华人民共和国促进科技成果转化法》及主席令](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/201512/t20151204_122621.html)，2015-08-29 修正，修改决定自 2015-10-01 施行。第52条保留原法施行日 1996-10-01。固定文本为 `corpus/national/cn_04_028`。

单凭虚假证明不能认定欺骗。第48条第2款对违法泄密作转致规定。要适用第1款的罚款规定，须另核该款的欺骗要件，吊销营业执照还要求情节严重。

| 条款 | 核查问题和边界 | 定理 |
| --- | --- | --- |
| 第30条第1款、第2款及第48条两款 | 第30条第1款鼓励创办中介，列举交易场所、信息平台、信息检索、加工与分析、评估、经纪等服务。清单不封闭，也不要求全部兼营。四款映射均包含主体和相应的法定前提，核对抽取字段时处理第30条第2款的逗号和第48条第1款的句号差异，漏掉刑事追责尾句即拒绝。 | `paragraph_decoding` |
| 第30条第2款 | 中介机构提供服务时，公正或客观任一缺失可确认违反原则。虚假信息、虚假证明分别受禁。服务中知悉国家秘密或当事人的商业秘密即负保密义务，泄露待查不消灭义务。 | `principles_iff`、`false_supply_iff`、`confidentiality_iff`、`secrecy_pending_disclosure` |
| 第30条第2款、第48条第1款 | 核实科技服务机构或其从业人员违反本法。故意提供虚假信息、实验结果、评估意见等并欺骗当事人，或与一方串通欺骗另一方，任一路径足以触发。虚假证明是否落入“等”另核。排除串通时，证明失实不能补足故意，故意待查也不能按否定处理。 | `fine_iff`、`false_without_intent`、`pending_intent` |
| 第48条第1款 | 政府有关部门依管理职责责令改正、没收违法所得并处罚款。情节严重另有吊照依据。给他人造成经济损失与构成犯罪分别对应民事赔偿和刑事追责，不以严重为前提。 | `sanctions`、`collusion_pending_severity` |
| 第48条第2款、第30条第2款 | 中介机构或其从业人员违反本法泄露上述任一类秘密，转依有关法律、行政法规追责。单独泄密不推出第1款处罚。本款未另列知悉渠道。 | `referral_iff`、`worker_disclosure` |
| 第30条第2款 | 中介机构提供服务时，虚假信息和虚假证明均已排除，才能排除失实提供。一项已排除、另一项待核，结论仍待核。 | `review_negated_iff` |
| 第48条第1款 | 主体与违反本法已确认时，排除罚款依据须同时排除两条欺骗路径。已排除情节严重，可单独排除吊照依据。 | `basis_negated_iff` |
| 第48条第2款 | 主体、违反本法、泄露任一已排除，或两类秘密均已排除，才排除本款转致。 | `disclosure_negated_iff` |

**复现**　运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_028 --articles 30 48`，在依赖已构建的仓库运行 `lake env lean CnLaw/Semantics/Administrative/TechnologyTransfer/ServiceIntegrity.lean`。输入固定同一主体与事件，缺证或冲突填 `undetermined`。查看两个 `example`。中介提供失实证明且违法泄露商业秘密，排除故意与串通时，`review` 的失实禁令与 `disclosure` 的转致成立，`basis` 的罚款依据排除。另一例中，科技服务机构虽无虚假材料却串通欺骗，情节未达严重、造成经济损失、犯罪待查，依次得到罚款成立、吊照排除、赔偿成立、刑事待查。

**适用边界**　分别外核科技服务与科技中介身份、违反本法、欺骗、严重性、因果损失及犯罪。保留第48条原称“工商行政管理部门”。不判断现行职权承继、个人行为如何归责执照持有人、罚款金额、实际所得、赔偿数额或其他规范下的责任。否定只排除所查询的条款依据。
