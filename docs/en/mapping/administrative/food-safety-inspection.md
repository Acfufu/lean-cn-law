## Batch testing and signatures on food inspection reports

Module `CnLaw.Semantics.Administrative.FoodSafety.InspectionReports`, namespace `CnLaw.Semantics.FoodSafety.InspectionReports`.

The [Food Safety Law of the People’s Republic of China](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202603/t20260325_4565776.html) (`cn_04_052`) was amended for the third time and promulgated on 2025-09-12, [effective 2025-12-01](https://www.cqrd.gov.cn/web/article/1418179770213404672/web/content_1418179770213404672.html). The quotations checked on 2026-12-19 match the pinned mirror `lexifina/china-law@8cfb75cf/法律/食品安全法`. A search since 2026-08-28 found [the market regulator’s consultation follow-up](https://www.samr.gov.cn/hd/zjdc/jgfk/art/2026/art_a2ebfc33cfb64200a0079de176c18e8b.html) and no later adopted text.

| Provision | Conditions and limits | Theorem |
| --- | --- | --- |
| 81(1) | Each outgoing batch of infant formula food must be tested. Testing satisfies the requirement without removing it. A confirmed omission differs from missing evidence. | `formula_batch_omission` |
| 84(1) | Absent a statutory exception, the testing institution must obtain recognition before testing. If another law applies or its applicability is uncertain, the general rule leaves admission unresolved. | `food_recognition_timing` |
| 85(1) | The institution must designate the person who independently performs the test. A confirmed failure on either point suffices even if the other is unknown. | `food_inspector_independence` |
| 86(1) | A report needs the institution’s official seal plus the inspector’s signature, seal or both. Only these formalities are tested. | `food_report_signatures` |
| 89(1) | A food producer may test its own products or commission an institution meeting the Act’s requirements. An unsuitable contractor leaves self-testing available. Even with both routes open, a batch under Article 81 can go untested. | `food_producer_route_limits`, `formula_routes_without_testing` |
| 90(1) | For additive testing, Articles 85 and 86 apply separately. A properly signed and sealed report can accompany a test that lacked independence. | `additive_inspection_components`, `additive_form_without_independence` |
| 81, 84–86, 89, 90 | Each check has its own scope. A mismatched actor, uncertain scope or conflicting scope evidence leaves that check unresolved. | `food_inspection_scope_pending` |

Institutional compliance under Article 89 requires separate evidence. Prior recognition under Article 84 alone cannot establish it. The checks do not decide report validity, liability or the meaning of another statute. Unknown facts stay unresolved unless other evidence settles the particular condition.
