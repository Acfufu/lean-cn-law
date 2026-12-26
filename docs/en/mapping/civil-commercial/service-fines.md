## Who faces a fine for unlicensed electronic certification or late reporting of a shutdown?

Module `CnLaw.Semantics.CivilCommercial.ElectronicSignature.ServiceFines`, namespace `CnLaw.Semantics.ElectronicSignature.ServiceFines`.

[Electronic Signature Law of the PRC, MIIT text](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_4ed0e4a46946479c90a9e0f2c76a11ef.html), Articles 29 and 30, one paragraph each. The law took effect on 1 April 2005 and was amended on 24 April 2015 and 23 April 2019. [The latter amendment took effect on promulgation](https://www.12371.cn/2019/04/24/ARTI1556066135235686.shtml). Both articles were compared with the pinned 2019 edition of `cn_03_019` on 26 December 2026. The State Council department responsible for the information industry administers both provisions.

| Provision | Test and outcome | Proofs |
| --- | --- | --- |
| Art. 29, first two clauses | Providing services without permission triggers a cessation order and fine. All unlawful gains are confiscated if present. A licence or absence of service defeats the trigger even if the other fact is unknown. Once unlicensed service is established, confirmed gains of unknown size still trigger confiscation. Unknown existence leaves confiscation open. Neither case supplies fine bounds. | `service_scope`, `proceeds`, `unpriced` |
| Art. 29, last two clauses | Zero gains or gains below CNY 300,000 bring a fine of CNY 100,000–300,000. At or above the threshold the fine is one to three times the gains. Both ranges include their endpoints. | `service_band`, `closed_band`, `common_fine` |
| Art. 29, checking a proposed fine | Without bounds, no proposed amount can be confirmed. A failed amount check alone does not establish whether the fine applies. | `no_band_no_confirmation` |
| Art. 30 | Actual suspension or termination and a missing or late report to the department expose the manager directly in charge to CNY 10,000–50,000 inclusive. A plan alone is insufficient. Timely reporting or exclusion of the person's supervisory role defeats this trigger even with other facts outstanding. | `supervisor_result`, `endpoint_split` |

To reproduce the comparison, open the [model](../../../../CnLaw/Semantics/CivilCommercial/ElectronicSignature/ServiceFines.lean) and use gains of 29999999, 30000000 and 30000001 fen for an unlicensed operation. The respective ceilings are CNY 300,000, 900,000 and 900,000.03. The two bands share only CNY 300,000 and only when upper-band gains equal the threshold.

If unlicensed service is established but the existence of gains is unknown, the fine still applies and confiscation remains open. With no bounds, a proposal of one fen cannot be confirmed. With confirmed zero gains, one fen falls below the statutory minimum. A proposal of CNY 100,000 falls within the range for zero gains.

In the shutdown examples at the end, subtract the reporting date from the actual shutdown date. Negative leads mean reporting afterwards. For the responsible manager, 59 days triggers a fine and 61 days does not. Following the comparison in [Article 23(2)](electronic-signature-evidence.md), exactly 60 days suffices under an inclusive reading and fails under a strict reading. At exactly 60 days an unresolved reading leaves liability open. Unknown reporting facts also leave it open when the shutdown and role are established. Notification of interested parties and negotiations over transfer cannot substitute for reporting.

Role, permission, unlawful gains and effective reporting dates require external findings. The model leaves selection of the fine, cumulative sanctions, general mitigation or exemptions, review procedures and authoritative interpretation of the endpoint outside its scope.
