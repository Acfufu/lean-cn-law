---

## Who hears an administrative case, and how do debate, supervision and interference differ?

Module `CnLaw.Semantics.Procedural.AdministrativeLitigation.TrialSafeguards`, namespace `CnLaw.Semantics.AdministrativeLitigation.TrialSafeguards`.

[Administrative Litigation Law of the PRC](https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf) (`cn_09_002`), [second amendment adopted and promulgated 2017-06-27, effective 2017-07-01](https://www.spp.gov.cn/zdgz/201706/t20170628_194097.shtml). Checked on 2026-12-19 against pages 536–538 of the NPC Standing Committee Gazette. The quoted passages match the pinned mirror `lexifina/china-law@8cfb75cf/法律/行政诉讼法`.

| Article | Separate questions in the same administrative case | Proofs |
| --- | --- | --- |
| 17 | Jurisdiction of the Supreme People's Court under this article requires a first-instance case and a finding that it qualifies as major and complex nationwide. The latter is an external assessment. Counting regions alone cannot establish it. | `trial_national_conditions` |
| 4.1 | Interference with lawful independent adjudication by any administrative organ, social organization or individual suffices. A negative finding requires ruling out all three sources. | `trial_interference_sources` |
| 5 | The court must base its decision on facts and apply the law as its standard. Evidence in the file or a citation alone does not establish actual reliance. | `trial_basis_both` |
| 6 | For each challenged administrative act requiring review, check both the identity of the act and whether the court examined legality. Reviewing another act cannot suffice even if both Article 5 requirements hold. | `trial_review_components`, `trial_wrong_object` |
| 10 | If a party did not speak, distinguish absence of an opportunity, an unused opportunity and uncertainty. Conflicting records of no opportunity and actual exercise on the same occasion leave both factual findings open while preserving the right. All three results remain open without confirmed party status. | `trial_debate_denial`, `trial_debate_unconfirmed_party` |
| 11 | A people's procuratorate has supervisory authority. Supervising only the original administrative act does not establish supervision of litigation. Both results remain open unless the actor is a confirmed procuratorate. The right to debate and supervisory authority can coexist. Individual interference requires separate evidence. | `trial_supervision_object`, `trial_supervision_not_interference` |

Suppose the record rules out interference by administrative organs and social organizations and confirms procuratorial supervision of litigation. If individual interference is uncertain, the overall finding remains open. Proof of individual interference changes that finding without changing supervisory authority.

The model distinguishes established, negated and unresolved facts. Its treatment of conflicting records is a modeling convention. Article 4 covers only the sources listed in paragraph 1. Classification of conduct as interference is external. Article 6 leaves the legality of the act itself open. Articles 10 and 11 do not determine the legality of restrictions on debate or specific supervisory measures. Other grounds for jurisdiction outside Article 17 require separate review.
