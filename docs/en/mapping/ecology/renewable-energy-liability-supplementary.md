---

## Renewable Energy Law · Legal liability and supplementary provisions (Articles 28–33)

[Renewable Energy Law of the PRC](https://www.nea.gov.cn/2011-11/21/c_131260380.htm) (`cn_07_014`), amended on 2009-12-26, [amendment effective](https://jjjcz.mee.gov.cn/djfg/gjflfg/fl/200912/t20091201_444406.html) on 2010-04-01. Module [`CnLaw.Semantics.Ecology.RenewableEnergy.LiabilityAndSupplementary`](../../../../CnLaw/Semantics/Ecology/RenewableEnergy/LiabilityAndSupplementary.lean), namespace `CnLaw.Semantics.Ecology.RenewableEnergy.LiabilityAndSupplementary`.

| Article | Rule and public theorems | Effect of changing the facts |
| --- | --- | --- |
| 28 | `evaluateOfficialLiability` · `art28_official_liability_iff` | Any of the three enumerated supervisory failures (unlawful licensing decision, failure to investigate discovered violations, or other dereliction of supervision duties) triggers a rectification order and administrative sanctions for responsible personnel; criminal liability additionally requires constituting a crime. |
| 29–31 | `evaluateEconomicLossPenalty` · `art29_to_31_penalty_iff`, `art29_grid_penalty_iff`, `art31_petroleum_penalty_iff`, `art29_to_31_zero_loss_rejects_positive_fine` | Grid enterprises (Article 29), gas/heat network operators (Article 30), or petroleum sales enterprises (Article 31) breaching their respective mandatory acceptance or inclusion duties and causing economic loss incur compensation liability and a deadline rectification order; refusal to rectify triggers a fine up to and including the amount of the economic loss (at 1000 fen loss, 1000 fen is within cap and 1001 fen exceeds cap; at 0 fen loss, any positive fine exceeds the statutory ceiling). |
| 32 | `art32DefinitionsRule` · `art32_definitions_iff` | Formalizes the statutory requirements for biomass energy, independent renewable power systems, energy crops, and bio-liquid fuels. |
| 33 | `art33CalendarPhases` · `art33_calendar_partition_iff` | Validates Gregorian calendar dates and partitions pre-2006-01-01 (not in force), 2006-01-01 to 2010-03-31 (2005 original window), and 2010-04-01 onward (2009 amended edition window), rejecting invalid dates such as 2006-02-29. |

The module declares projections for available records across six articles. Upstream extraction notes: Article 28 drops the opening 53 characters and all three enumerated items (94 of 171 material characters) from its upstream quote, so this module maps the complete verbatim text while projecting only the upstream stem; Articles 28–31 record liability categories in upstream `scope`; Article 32 attaches all five definition records to the parent paragraph path rather than child item paths.

### Who may order rectification within a time limit?

In paragraph 1 of each article, the model distinguishes breach, loss to the specified producer, compensation, the order, refusal and the fine. The enterprise must have breached the referenced duty and thereby caused the specified loss. Given those facts, the following tests check the proposed issuer against the 2009 text.

| Article | Theorem | Breach and injured producer | Issuer of the order |
| --- | --- | --- | --- |
| 29 | `art29_order_status` | Grid enterprise fails to complete renewable electricity purchases under Article 14, harming a renewable generator | National electricity regulator |
| 30 | `art30_order_status` | Network operator denies admission to biomass-derived gas or heat meeting urban network entry standards under Article 16(2), harming its producer | Provincial government department responsible for energy |
| 31 | `art31_order_status` | Petroleum seller fails to include nationally compliant bio-liquid fuel as prescribed under Article 16(3), harming its producer | State Council energy department or the provincial department above |

`art30_art31_order_separation` shows why confirmed central energy authority status suffices under Article 31 even when provincial status remains unresolved. Article 30 still requires provincial status. This inquiry leaves actual issuance, institutional succession and authority to impose a fine for separate review.

`art29_to_31_fine_negative_iff` and `art29_to_31_positive_fine_exists` distinguish refusal from the amount test. With the common conditions and refusal established, equality passes the ceiling test. With the common conditions met and refusal unresolved, a proposal equal to the loss remains unresolved. One fen more fails. A positive amount within the ceiling exists exactly when liability and refusal are established and the loss amount is positive. The ceiling alone neither sets the actual amount nor authorizes a zero fine.

| Theorem | Boundary checked |
| --- | --- |
| `art30_art31_order_separation` | Central authority confirmed, provincial status unresolved |
| `art29_to_31_fine_negative_iff` | A negated prerequisite or an excessive amount |
| `art29_to_31_one_fen_boundary` | Equality preserves refusal status, one fen more fails |
| `art29_to_31_positive_fine_exists` | Whether any positive amount passes the test |

Amounts are supplied in whole, nonnegative fen. If the loss amount is unknown, leave the ceiling test open. The conditions for compensation and the order can still be assessed separately.

The model reuses the national audit’s zero ceiling proof. A zero amount alone leaves an unresolved loss fact unresolved. Article 16(3) refers to rules of the State Council energy department or provincial government. Article 31 lists the provincial energy department for the order.
