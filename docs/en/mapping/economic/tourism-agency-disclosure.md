## Online travel agency business and tourism information websites

Module `CnLaw.Semantics.Economic.Tourism.AgencyDisclosure`, namespace `CnLaw.Semantics.Tourism.AgencyDisclosure`.

The [Tourism Law of the People’s Republic of China](https://lyfw.mct.gov.cn/site/special/details?id=1599) (`cn_05_045`) follows the [second amendment effective 2018-10-26](https://www.guide.gov.cn/zwgk/fdzdgknr/flfg/gjfg/content_595519). On 2026-12-19 the cited passages matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/旅游法`. The [decision amending fifteen laws on 2026-11-06](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) did not include this law. A search of public records after 2026-08-28 found no later adopted edition.

This module covers only Article 48. Existing main models for travel agency information, contracts and notices are in the corresponding maps such as [travel information](tourism-travel-information.md).

| Provision | Facts and results | Proofs |
| --- | --- | --- |
| 48(1) | For online travel agency business, a licence alone does not suffice. Missing or inconspicuous licence information on the homepage still fails the display requirement. When online operation is uncertain, each deficiency remains unresolved unless its own requirement is met. | `online_display_defect`, `online_business_pending` |
| 48(2) | A website publishing tourism business information must ensure truth and accuracy. Even a publisher without online agency sales can fail this test. | `website_accuracy_check`, `publishing_without_online_sales` |
| 48 | When the actor, scope or evidence is unconfirmed or conflicting, both judgments remain undetermined. | `disclosure_scope_pending` |

**Reading the results**

Article 48(1) outputs two separate deficiencies; a publisher without a licence is still checked for homepage display. Check first whether the duty is triggered, then whether a triggered duty is unmet. A negative second component may mean only that the duty was not triggered. The first input is confirmed by the reviewer for actor, scope and evidentiary consistency; pass undetermined on conflict. Article 48(2) checks only the published information, not licensing. These counterexamples address misreadings and do not establish a statutory defect.
