---

## Can a domestic lessor rely on the general service rule for real estate abroad?

[Value Added Tax Law of the People's Republic of China](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html) (`cn_05_067`, adopted 2024-12-25, effective 2026-01-01), Articles 3, 4 and 6. Determine domestic consumption of services and intangibles separately under Article 4 of the [implementing regulations](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html).

Consider two paid transactions by one domestic supplier, neither excluded by Article 6. A lease of foreign real estate follows the location of the property. The lessor's domestic status cannot make that transaction domestic. For another service within Article 4 item 4, a domestic seller suffices even if consumption is abroad. Tax relief is a separate question.

Module `CnLaw.Semantics.Economic.ValueAddedTax.DomesticSupplies`, namespace `CnLaw.Semantics.ValueAddedTax.DomesticSupplies`.

| Provision | Facts and result | Theorems |
|---|---|---|
| 4, items 1–4 | The four transaction categories correspond to items 1 to 4. Classify the transaction first, then evaluate the relevant facts. Check dispatch or location for goods. Only location matters for sales and leases of real estate and transfers of natural resource use rights. Check issuance or seller for financial products, and consumption or seller for remaining services and intangibles. Either confirmed alternative suffices. Both must be negative to rule out domestic status. | `fixed_location`, `alternative_places` |
| 6, items 1–4 | Employee services for wages from the employer, administrative or public institution fees or government funds, lawful expropriation or requisition compensation and deposit interest are excluded. One confirmed ground suffices. With none confirmed and some unresolved, exclusion is pending. | `exclusion_yes`, `exclusion_no`, `exclusion_pending` |
| 3 paragraphs 1 and 2 with 4 and 6 | Given a classified transfer or service, check consideration, domestic status and exclusions. Wage services are excluded even if location is unknown. A paid domestic service with only wage status unresolved remains pending. | `ordinary_yes`, `ordinary_no`, `ordinary_pending`, `overseas_lease_vs_service`, `wages_override` |

The model checks ordinary sales under Articles 3, 4 and 6 only. A positive result leaves special exclusions to be checked separately. For example, asset transfers in a restructuring meeting all four conditions in Section II(1) of [Ministry of Finance and State Taxation Administration Announcement No. 13 of 2026](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5247494/content.html) fall outside VAT. The model cannot determine final taxability.

First classify the unit's or individual's transfer of ownership of goods or real estate, provision of a service or transfer of ownership or use of an intangible, and identify the applicable location rule. Unknown classification cannot default to general services. A negative answer leaves imports and Article 5 deemed transactions to separate review. Rates, exemptions, withholding and tax due are outside scope.
