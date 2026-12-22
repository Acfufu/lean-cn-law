---

## 行政案件由谁审理，怎样区分辩论、监督和干涉？

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.TrialSafeguards`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.TrialSafeguards`。

[《中华人民共和国行政诉讼法》](https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf)（`cn_09_002`）[2017-06-27 第二次修正并公布，2017-07-01 施行](https://www.spp.gov.cn/zdgz/201706/t20170628_194097.shtml)。2026-12-19 核对全国人大常委会公报第 536–538 页，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/行政诉讼法` 一致。

| 条款 | 同一行政案件中要分开查明的事实 | 证明 |
| --- | --- | --- |
| 17 | 最高人民法院依本条管辖须同时具备第一审属性和全国范围内重大、复杂的认定。后一项由外部综合核定，不按涉案地区数自动判断。 | `trial_national_conditions` |
| 4.1 | 法院依法独立审判时，行政机关、社会团体、个人中任一类的干涉已证实即可确认存在干涉。须逐类排除才能否定这三类干涉。 | `trial_interference_sources` |
| 5 | 以事实为根据和以法律为准绳须兼具。卷内有证据或列出法条，本身不足以确认法院采用了这些依据。 | `trial_basis_both` |
| 6 | 对每个应审查的被诉行政行为，既查对象是否相符，又查是否涉及合法性。即便第 5 条两项齐备，审查其他行为仍不能满足本项。 | `trial_review_components`、`trial_wrong_object` |
| 10 | 当事人未发言时，区分未获机会、有机会未行使、机会待核。若记录既否定提供机会又确认行使同一次机会，保留权利，两项事实判断待核。主体未确认为当事人时三项均待核。 | `trial_debate_denial`、`trial_debate_unconfirmed_party` |
| 11 | 人民检察院有法律监督权。仅监督原行政行为，不能据此确认监督对象是行政诉讼。主体未确认为检察院时两项待核。辩论权和检察监督权可以并存，是否有个人另行干涉仍须取证。 | `trial_supervision_object`、`trial_supervision_not_interference` |

例如，行政机关和社会团体的干涉均已排除，另有人民检察院监督诉讼的记录。个人干涉尚未查明时，干涉判断仍待核。若证实个人干涉，结论就变为存在干涉，检察院的监督权限不变。

成立、否定、待核分别记录。事实矛盾的处理是建模约定。第 4 条只查第 1 款明列来源，具体行为是否构成干涉由外部核定。第 6 条不评价被诉行为最终是否合法。第 10、11 条不判断辩论限制或具体监督措施是否合法。第 17 条之外的管辖依据另核。
