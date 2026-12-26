## 外贸经营者提交资料后，谁须保密，泄露后如何追责和寻求救济？

[商务部公布的《中华人民共和国对外贸易法》及主席令第六十七号](https://www.mofcom.gov.cn/zfxxgk/gkml/art/2025/art_fdc193e921ce4a298fe46e85c242b54e.html)，2025-12-27 修订，依第83条自 2026-03-01 施行。对应 `cn_05_020`，模块与命名空间均为 `CnLaw.Semantics.Economic.ForeignTrade.InvestigationConfidentiality`。

以下结论以本版法律适用为前提。第82条排除中华人民共和国的单独关税区。地域归属待核时，暂不能据此作出个案结论。第80条所涉特别规定另核。

假设经营者交出的报价表已认定属于商业秘密。即使提交依据待核，有关部门仍须为提供者保密。若同时属于第43条第2款和第78条第1款范围的工作人员泄露该表，已确认其知悉内容，但无法确定是否在调查中知悉，第43条第2款仍待核，第78条第1款的处分事由已成立。是否构成犯罪、是否存在可争议的行政行为，均需独立证据。

| 条款 | 原文投影 | 判断范围 | 定理 |
| --- | --- | --- | --- |
| 15 | `submissionProjection`, `confidenceProjection` | 经营者按国务院对外贸易主管部门或国务院其他有关部门依法作出的适用规定，向有关部门提交与其经营有关的文件及资料。另核接收部门对提供者商业秘密的保密义务。 | `document_outcomes`, `submission_iff`, `provider_secret` |
| 43(1) | `assistanceProjection` | 有关个人、组织均须配合、协助调查。调查进行中而关联性待核时，义务待定。 | `cooperation_status`, `cooperation_iff`, `cooperation_pending` |
| 43(2) | `investigationProjection` | 国务院对外贸易主管部门、国务院其他有关部门及其工作人员不得泄露或非法向他人提供调查中知悉的国家秘密、工作秘密、商业秘密、个人隐私和个人信息。仅提供且合法，未发生泄露时，本项不成立。 | `disclosure_iff`, `investigation_scope`, `investigation_to_discipline` |
| 78(1) | `misconductProjection` | 本法管理部门工作人员知悉上述信息的来源不限于调查。滥用职权、玩忽职守、徇私舞弊各自足以触发处分。两款均须另核是否构成犯罪才追究刑责。 | `disclosure_outcomes`, `knowledge_outcomes`, `source_pending_diverges`, `staff_scope`, `department_not_staff`, `independent_misconduct` |
| 78(2) | `propertyProjection` | 两种读法均要求依本法负责对外贸易管理的部门的工作人员利用职务便利。非法收受他人财物时，还须为他人谋利。索取他人财物时，分别按谋利只修饰收受或同时修饰索取计算。 | `property_outcomes`, `receipt_outcomes`, `property_scope`, `receipt_agreement`, `receipt_requires_benefit`, `demand_outcomes`, `demand_difference`, `no_office_no_ground` |
| 79 | `reviewProjection` | 对外贸易活动当事人不服本法管理部门作出的行政行为，分别核对依法申请行政复议、向人民法院提起行政诉讼的条件。 | `remedy_outcomes`, `routes_iff`, `act_pending` |

每次核对一项属性。资料兼有个人信息和商业秘密时分别检查。可选分类待核用 `none`，确认在列举外才用 `outside` 或 `Capacity.outsider`。救济路径逐一核对。知悉来源待核用 `sourcePending`，连知悉与否也未确定用 `unknown`。同一工作人员在两条的部门范围须分别核实。

假设工作人员符合两条的主体条件，已确认其非法向他人提供含个人信息的材料，且未另行泄露，已排除三项其他失职事由。若尚不能确认其知悉内容，两条的披露判断均待核。若已确认知悉，仅调查来源待核，第43条第2款仍待核，第78条第1款的处分事由成立。若确认未曾知悉，两条的披露事由均不成立。刑责还须核对是否构成犯罪。

沿用报价表的例子，保持第43条的部门资格成立，假定是否构成犯罪待核。若该部门是否依本法负责对外贸易管理仍待核，第78条第1款的处分和刑责均待核。若已排除该项职责，本款的两项后果均不成立。

第78条第二款中，符合身份的工作人员利用职务便利索取他人财物，谋利事实待核时，若谋利仅修饰收受，处分事由成立。若同时修饰索取，处分事由待核。前一种读法下，刑责取决于是否构成犯罪。后一种读法下，刑责须同时核对谋利与犯罪成立。两种读法均待法学复核。第79条不推断复议前置、期限、同时受理或胜诉。模型不决定处分种类或刑罚。

各项必备条件中有一项被否定，该分支就不成立。全部成立时该分支成立，其余情形待核。多个可选事由中有一项成立即足够，全部否定才排除，其余情形待核。第43条第2款和第78条第1款共用同一次披露的事实，表中第78条第1款的联合证明同时核对调查禁令、处分和刑责。

第78条第2款中，假定工作人员身份和利用职务便利已确认。非法收受他人财物时，两种读法的处分事由均随为他人谋利的认定变化。谋利成立时，犯罪成立、待核或否定，刑责分别成立、待核或否定。谋利待核而犯罪已否定时，处分待核、刑责不成立。谋利被否定时，两项均不成立。若还不能确定财物行为类别且谋利已否定，仅修饰收受的读法仍可能涉及索取，处分待核。另一读法下处分事由已排除。

在仓库根目录查看七条记录并复现证明和文末示例。第15条同款两句分别匹配两项义务。每条投影映射整句或整款引文，单独核对事项。投影核对关系、主体、事项和条件，其余额外字段保持为空。法源核验与事实认定分开。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_020 --articles 15,43,78,79
lake env lean CnLaw/Semantics/Economic/ForeignTrade/InvestigationConfidentiality.lean
```
