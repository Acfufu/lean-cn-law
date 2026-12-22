## Copying collections, accessible provision and circumvention

Module `CnLaw.Semantics.CivilCommercial.IntellectualProperty.CopyrightAccess`, namespace `CnLaw.Semantics.CopyrightAccess`.

[Copyright Law of the People’s Republic of China](https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html) (`cn_03_004`), third amendment on 2020-11-11, effective 2021-06-01.

Check a library’s preservation copy and subsequent delivery separately. Article 24(1) expressly dispenses with both permission and remuneration. The [use model](copyright-ownership.md) checks the full route. Article 42(2) illustrates why permission alone is inconclusive. Its recording exception requires payment. Failure leaves other grounds and liability open.

| Provision | Test and scope | Proof |
| --- | --- | --- |
| 24(1)(8) | An eligible institution copies a work in its own collection for display or preservation of an edition. Publication is irrelevant. A failed mandatory element or two excluded purposes defeats the route. Inconclusive evidence otherwise remains pending. | `collection_route_iff`, `collection_excluded_iff`, `collection_pending_iff` |
| 24(1) | Credit the author and title, preserve normal exploitation and avoid unreasonable prejudice to the copyright holder’s legitimate interests. | `collection_compliant_iff` |
| 24(1)(8), 49(2) | Compliant preservation can still involve prohibited intentional circumvention without permission when all exceptions are excluded. | `preservation_with_bar` |
| 24(1)(12), 50(1)(2) | Supply a published work to people with reading disabilities in a format they can perceive. The corresponding circumvention ground also requires no profit motive and no normal access. Even when circumvention is permitted, missing author credit fails the express test in Article 24(1). If all other conditions hold, uncertainty about author credit leaves the result pending. Check [Article 19 of the Implementing Regulations](https://www.ncsti.gov.cn/zcfg/flfg/202104/t20210416_29971.html) separately for a different agreement or a mode of use that makes attribution impossible. | `accessible_crossing`, `bypass_without_credit` |
| 49(2), 50(1) | Assume the express conditions in Article 24(1) hold, circumvention is intentional and unauthorized, and no other exception applies. Normal access or a profit motive triggers the bar. Both absent clears it. Remaining cases are pending. | `accessible_bar_status` |

The [technical measures model](copyright-neighbouring-rights.md) presupposes an effective measure under Article 49(3). Assess normal access separately from normal exploitation. Other grounds such as official duties and teaching are excluded only in isolated scenarios. Article 50 still bars supplying circumvention technology, devices or components to others and infringing other rights. Treat conflicting evidence as undetermined.

The [interim provisions on accessible copies](https://www.ncac.gov.cn/xxfb/tzgg/202409/t20240913_864532.html) took effect on 1 August 2022. Article 3(8) also requires a non-profit purpose for making and supplying these copies under Article 24(1)(12). Article 4 addresses circumvention separately. The profit-motive example isolates the statutory tests. It does not establish compliance with those provisions.
