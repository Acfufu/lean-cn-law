# Can patent damages be ruled out while the grounds remain uncertain?

Module `CnLaw.Semantics.CivilCommercial.IntellectualProperty.PatentDefenseEffects`, namespace `CnLaw.Semantics.PatentDefenseEffects`

The [Patent Law of the People's Republic of China](https://www.cnipa.gov.cn/art/2020/11/23/art_97_155167.html) was amended for the fourth time on 17 October 2020. The [amendment](https://www.cnipa.gov.cn/art/2020/10/18/art_53_153525.html) took effect on 1 June 2021. Assess one challenged act governed by this edition.

| Provision | Test and effect | Theorem |
| --- | --- | --- |
| Article 67(1) | If the accused proves that the technology or design implemented is prior art or a prior design, there is no infringement. The source of an infringing product need no longer be considered. | `effects_exact` |
| Article 77(1) | Use, offering for sale or sale for production or business purposes of an infringing product made and sold without authorization is exempt from damages if the actor neither knew nor should have known and proves ordinary commercial acquisition with evidence consistent with trade practice. Manufacture or import alone falls outside this list. | `effects_exact`, `damages_exact` |

Article 67 applies within a patent infringement dispute. For Article 77, assess the product provisionally before applying Article 67. If Article 67 succeeds, the model records no infringement even when the provisional facts also satisfy the source defense.

Knowledge and acquisition follow [Article 25 of Patent Infringement Interpretation II](https://ipc.court.gov.cn/zh-cn/news/view-6238.html). This analysis assumes the 2020 revision applies alongside the statute. The [revising decision](https://www.court.gov.cn/xinshidai/xiangqing/282641.html) took effect on 1 January 2021. A user's proof of reasonable payment concerns an exception to cessation relief. The damages exemption requires no such additional proof. The model decides neither cessation nor pleading order.

Suppose only two accounts of one sale remain possible. One proves prior art but lacks source evidence. The other fails Article 67 and satisfies Article 77. Both rule out infringement damages. Add an account where Article 67 fails and the seller should have known, and the result becomes uncertain. If every account fails both defenses, only these two grounds are excluded. The alternatives must be nonempty and exhaustive. Technical or design comparison, provisional product classification, evidence assessment and completeness of the alternatives remain external.
