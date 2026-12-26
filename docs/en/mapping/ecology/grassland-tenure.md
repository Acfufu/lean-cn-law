## Grassland tenure · Is the right of use unassigned or simply unverified?

Consider a county government reviewing state-owned grassland. If the user has been lawfully designated, the authority registers the right of use, issues a certificate and confirms that right. If no use right has been assigned, the authority enters the land in the register and protects and manages it. A missing certificate in the file leaves both questions open. For collectively owned land, Article 11(3) assigns the ownership certificate to the county government. A higher government cannot rely on this paragraph alone for that role.

Module `CnLaw.Semantics.Ecology.Grassland.Tenure`, namespace `CnLaw.Semantics.Ecology.Grassland.Tenure`.

[Chapter II of the Grassland Law](https://www.forestry.gov.cn/c/www/gkbmgz/300097.jhtml) is read in the text amended on 29 April 2021. The [decision of 6 November 2026](https://yjj.huangshi.gov.cn/ajdt/aqyw/202611/t20261110_1372875.html) amended only Article 17(2) of this law. The [tenure model](../../../../CnLaw/Semantics/Ecology/Grassland/Tenure.lean) covers Articles 9–12 and 16. See [contracts, adjustment and transfer](grassland-contract-adjustment.md) for Articles 13–15.

| Provision | Question | Theorems |
| --- | --- | --- |
| Article 9 | Has collective ownership under a statute been ruled out? The State Council exercises ownership on behalf of the state. Check encroachment, sale and other unlawful transfers separately from a lawful transfer of contractual management rights. | `state_title_iff`, `disposition_iff` |
| Article 10 | Is designation of a user permissible? The two listed kinds of user leave room for others with a legal basis. Check protection, development and rational use separately. | `designation_iff`, `care_iff` |
| Article 11(1)–(3) | Which duties apply given title, assignment of use rights and government level? A positive result for the use certificate, registration and management, or the ownership certificate excludes the other two. | `registration_exact`, `registration_exclusive` |
| Article 11(4) | Did a lawful change of title or use rights go unregistered? | `missing_change_iff` |
| Article 12 | Does a lawfully registered right fall under this protection? Has that particular right been infringed? | `registered_protection_iff`, `registered_rights_iff` |
| Article 16(1)–(2) | Have negotiations actually failed? Are the parties two organizations, two individuals, or one of each? | `forum_exact` |
| Article 16(3)–(4) | Can a party contest the government decision in court? Before resolution, has either party changed the use of the land or damaged the grassland or its facilities? | `suit_route_iff`, `standstill_iff` |

### Which government may handle a dispute once negotiations fail?

Two organizations go to a government at or above county level. Where at least one individual is involved, a township government can also handle the dispute. If negotiations have failed but the party types are unknown, the township route remains open to verification. The route at or above county level still applies. Failure to negotiate and unsuccessful negotiations are distinct facts.

Evidence must establish title, territorial competence, resolution and infringement. Article 16(3) provides for judicial relief in accordance with law. A challenge to an administrative decision affecting previously acquired ownership or use rights in natural resources may require prior administrative reconsideration under [Article 23(1)(2) of the Administrative Reconsideration Law](https://hunca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_719196b6d7e540dc8adbe8b009933b04.html). The model does not determine whether a direct suit is admissible.

### What does the record establish for Article 12?

The [statutory text](../../../../corpus/national/cn_07_003/articles/第012条.md) protects two kinds of registered rights and separately prohibits infringement by any organization or individual. The [extracted record](../../../../CnLawNational/N/Ecology/S003.lean) quotes both parts. Its structured statement identifies only the protection of rights. The model separately checks the prohibition against the statute and does not count it as an independently extracted prohibition.
