## Veterinary practice after a successful review and the CNY 30,000 threshold

Module and namespace `CnLaw.Semantics.Economic.AnimalEpidemic.ClinicalPermit`

[Animal Epidemic Prevention Law of the People’s Republic of China](https://fgs.moa.gov.cn/flfg/202104/t20210425_6366545.htm), second revision 2021-01-22, effective 2021-05-01 under Article 113. The two Article 62 projections share the full paragraph. The six paragraphs underlying seven records match the pinned text in `corpus/national/cn_05_027/articles`.

| Article | Findings and outputs | Proofs |
| --- | --- | --- |
| 62 | Institutions apply to the local agriculture and rural affairs authority at or above county level. After acceptance it reviews under this law and the Administrative Licensing Law. A pass requires issuance, a failure requires notice and reasons. Pending review leaves both outcomes open. | `application_outcomes`, `review_routes` |
| 63 | Paragraph 1 checks the name, scope, practice site and legal representative or person in charge. For any change in recorded matters, paragraph 2 checks whether neither amendment nor replacement was requested. A filing alone cannot establish that the correct procedure was followed. Failure to file alone cannot establish lack of a permit. | `printed_complete`, `change_alternatives`, `update_not_loss` |
| 64 | Check protection, disinfection, isolation and clinical waste disposal under the national agricultural authority’s rules. Any confirmed omission fails this checklist. The Article 105(2) violation requires a separate finding. | `safeguard_gap` |
| 105 | Paragraph 1 tests actual practice without a permit. Even after a successful review, verify whether the permit was obtained for this activity. Order cessation, confiscate unlawful gains and fine. As gains rise from CNY 29,999.99 to 30,000 the inclusive range changes from 3,000–30,000 to 30,000–90,000. At and above the threshold use one to three times gains. | `order_gate`, `approval_is_not_receipt`, `known_gain`, `fine_exact`, `one_fen_switch` |
| 105 | For any gains and proposal, confirmed inactivity or a confirmed permit rules out the proposed fine on this direct route. If applicability remains unresolved, the final answer stays unresolved. | `permit_fine_gate_status` |
| 105 | When paragraph 1 applies but gains are unknown, cessation, confiscation and a fine remain due. Below CNY 3,000 is excluded. Every higher proposal including 3,000 admits both accepting and rejecting gain values. | `unknown_gain`, `gain_alternatives` |
| 105 | Paragraph 2 requires correction. Causal spread shifts the inclusive CNY 1,000–10,000 range to 10,000–50,000. With spread unresolved only 10,000 fits both. Amounts outside both fail and other amounts remain open. A serious violation also triggers revocation. | `hygiene_fine_gate`, `hygiene_bands`, `spread_unknown`, `revocation_gate`, `separate_consequences` |

Apply Article 105(1) here to activities requiring a permit. Verify permit status for the activity in question. An old permit alone does not settle it. With practice confirmed and both gains and proposed fine at CNY 30,000, the answer is no if licensed, yes if unlicensed and unresolved if permit status is unknown. The result `outside` excludes only the direct unlicensed-practice route.

Under the [Measures for the Administration of Animal Clinics](https://xmsyj.moa.gov.cn/gzdt/202209/t20220909_6408940.htm) (Ministry Order No. 5 of 2022, effective 2022-10-07 under Article 42), Article 14 requires an application to the original issuer within 15 working days after business registration changes for a new name or legal representative (person in charge). A change of site or scope requires a fresh licensing procedure and a replacement application. An ordinary amendment request after relocation defeats the claim that nothing was filed but does not meet this requirement. Check Article 32’s referral to Article 105(1) for practice beyond the licensed scope or failure to obtain a new permit after a site or scope change. Check Article 35(1) separately for failure to amend a name or representative. The model leaves these rules and Article 42’s one-year transition for previously licensed institutions to separate review.

Under Article 105(2), if the violation is unresolved, an amount outside the applicable range is still excluded. An amount within that range remains unresolved.

Use integer fen. For an active clinic with confirmed lack of a permit, pass `some 3000000` to `permitOrder.expected .established .negated`. It returns cessation, confiscation and a 3,000,000–9,000,000 fen range. Use `none` for unknown gains. The local agriculture and rural affairs authority at or above county level handles both paragraphs. For paragraph 2, the model requires a violation and tests causal spread and seriousness separately. Legal review is still needed on whether the higher range replaces the ordinary range and whether serious violations trigger revocation even without spread. It does not decide eligibility under Article 61, practitioner filing, other listed-by-extension matters, mitigation, enforcement feasibility, competing penalties or remedies.

Reproduce from the repository root after integration.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_027 --articles 62 63 64 105 --file CnLaw/Semantics/Economic/AnimalEpidemic/ClinicalPermit.lean
lake env lean CnLaw/Semantics/Economic/AnimalEpidemic/ClinicalPermit.lean
```
