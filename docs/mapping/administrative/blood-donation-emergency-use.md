## 应急临时采血后还要查用血计划吗？

模块 `CnLaw.Semantics.Administrative.BloodDonation.EmergencyUse`，命名空间 `CnLaw.Semantics.BloodDonation.EmergencyUse`。[源码](../../../CnLaw/Semantics/Administrative/BloodDonation/EmergencyUse.lean)

[《中华人民共和国献血法》第15、16、24条及主席令第93号](https://www.nhc.gov.cn/zwgk/falv/200804/060ad0954f5340dfbf1043c83d5d1239.shtml)（cn_04_032）于1997-12-29通过并公布，1998-10-01施行。[全国人大现行有效法律目录第12页](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=12)只列1997年通过。五款与固定语料 `corpus/national/cn_04_032/articles` 一致，保留“成份”原字。

医院为应急临时采血，随后用于临床。已查明采血安全要求未满足、未制定计划，是否滥用待核，其余要求满足。第15条第2款的许可依据成立。按第16条仍要核计划。模型分别输出已确认问题 `[collectionSafety, plan]` 和待核 `[abuse]`。只改变应急目的不会改变这两张清单。

| 条款与投影 | 解释与输入 | 定理 |
| --- | --- | --- |
| 15.1 `mobilizationProjection` | 国家提倡并指导择期手术患者自身储血。择期与否待核时，仍可识别家庭、亲友、所在单位、社会四类互助动员对象。 | `preparation_iff`、`preparation_pending` |
| 15.2 `permissionProjection` `safetyProjection` | 应急目的和临采方式均成立才能援引该许可。外供、非临时自行采集均不援引。实际临采即分别核采血、用血安全，目的待核也不免查。 | `basis_iff`、`basis_pending`、`safety_iff`、`pending_safety`、`purpose_no_waiver` |
| 16.1 `planningProjection` `prohibitedProjection` | 已发生临床用血。核计划、合理、科学三项。浪费、滥用各自独立，任一成立即列出。 | `either_prohibited`、`findings_iff` |
| 16.2 `promotionProjection` `rulemakingProjection` | 核医疗机构是否积极推行按实际需要的成份输血，不能凭一次未用成份血推定未推行。管理办法由国务院卫生行政部门制定。 | `clinical_iff`、`clinical_status` |
| 16.3 `innovationProjection` | 国家鼓励研究和推广。与前款制定管理办法的权限分开，不要求医院采用新技术。 | `policy_separate` |

第15条第2款只明列临时采集（`temporary`）。`otherCollection` 和 `supplied` 分别表示本机构非临时采集和外供，两者都不能援引这项许可。来源待核（`unresolved`）时，若已排除应急目的，也能排除这项依据。已查明未制定计划的，仍列入问题清单。

仅对已发生临床用血的医疗机构做条文分项核查。输入按原句肯定方向，浪费成立表示存在问题。来源未明且用血安全证据为否时，第15条临采安全问题待核。不能援引许可不等于违法。事实、医疗专业评价与具体管理办法另核。第13条核查和禁用见[既有专题](blood-donation-clinical-safety.md)。两条未规定单独救济或罚幅。

在已构建依赖的仓库根目录复现预检和叶模块编译。正式结论以 NormVerify 流水线为准。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_032 --articles 15 16 --file CnLaw/Semantics/Administrative/BloodDonation/EmergencyUse.lean
lake env lean CnLaw/Semantics/Administrative/BloodDonation/EmergencyUse.lean
```
