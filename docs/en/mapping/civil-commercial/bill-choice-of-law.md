---

## Which laws govern presentment and recourse periods for a cross-border cheque?

The [Negotiable Instruments Law of the PRC](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5211816/content.html) (cn_03_009) was amended with effect from 2004-08-28. Checked against the [China International Commercial Court text](https://cicc.court.gov.cn/html/1/380/385/12912.html) on 2026-12-21.

Module `CnLaw.Semantics.CivilCommercial.Bills.ChoiceOfLaw`, namespace `CnLaw.Semantics.Bills.ChoiceOfLaw`

A cheque is issued in China, endorsed abroad and payable in a third place. Assume no differing treaty provision takes priority on any of these questions. Even if the parties select the law of the place of payment for entries at issue, the recourse period follows the place of issue, the presentment period follows the place of payment and endorsement follows the place of that act.

| Provision | Test | Theorems |
| --- | --- | --- |
| Art. 94 | At least one relevant act must occur inside China and one outside. Evidence of a domestic act alone leaves the result open if other locations are unresolved. | `art94_places` |
| Art. 95(1) | Check a relevant treaty concluded or joined by China for each question. A differing provision takes priority unless China reserved that provision, in which case the statutory rule remains available. | `art95_treaty`, `art95_statute`, `art95_override` |
| Art. 96 | The debtor’s national law governs capacity unless it gives no or limited capacity and the law of the place of the act gives full capacity. If the first condition holds and the second is open, both grounds remain open. | `art96_exception`, `art96_pending` |
| Art. 97 | The law of the place of issue is the default for entries on drafts, promissory notes and cheques. Only a cheque admits the agreed alternative of the place of payment. Uncertainty about the agreement affects only the alternative. | `art97_entries`, `art97_reservation` |
| Art. 98 | Endorsement, acceptance, payment and guarantee each follow the law of the place of that act. | `art98_place_of_act` |
| Art. 99 | The period to exercise recourse follows the place of issue. | `art99_recourse` |
| Art. 100 | Presentment periods, the form of proof of dishonour and the time to issue that proof follow the place of payment. | `art100_presentation_and_proof` |
| Art. 101 | The procedure to preserve rights after loss of the instrument follows the place of payment. | `art101_preservation` |

Article 96 reports national law and the law of the place of the act, in that order. The other questions report grounds based on the places of issue, act and payment. Two positive grounds under Article 97 identify the default and the agreed alternative without applying both laws cumulatively. An overriding treaty provision displaces all these statutory grounds. Its own choice of law remains to be determined.

Locations, treaty scope and reservations, validity of the agreement, foreign law and capacity assessments require independent verification. The model covers matters expressly addressed in Articles 96–101. It leaves international usage under Article 95(2), competing treaties, actual time limits and substantive validity open. See also [Article 1 of the Supreme People’s Court interpretation on treaty application](https://www.court.gov.cn/fabu/xiangqing/421922.html).
