---

## Maritime Traffic Safety Law · Port clearance, reporting and sanctions

[Maritime Traffic Safety Law of the PRC](https://www.js.msa.gov.cn/art/2021/9/9/art_842_842.html), revised 29 April 2021, effective 1 September 2021 (`cn_04_005`). All five paragraphs of Articles 46 and 104 match lexifina/china-law@8cfb75cf including punctuation. Outside this topic, the mirror has only a heading for Article 113 while the official text includes its body. No quotation or registration relies on Article 113.

Module `CnLaw.Semantics.Administrative.MaritimeTraffic.PortPassage`, namespace `CnLaw.Semantics.MaritimeTraffic.PortPassage`. Vessel has the meaning in Article 117 of this Law. Each query concerns one movement. Facts may be established, negated or undetermined.

| Provision | Effect tested | Theorems |
| --- | --- | --- |
| Art. 46(1) | Vessels on international voyages entering or leaving a port of entry must apply for permission and submit to inspection. The maritime administration must grant or refuse permission within five working days of acceptance. Counts of 0, 4 and 5 are timely, 6 is late, and a missing count remains unresolved. | `application_iff`, `decision_iff` |
| Art. 46(2)–(3) | Foreign vessels temporarily entering waters closed to foreign traffic require permission under State Council rules. Domestic voyages trigger reporting to the maritime administration at either a port or an offshore loading or unloading station, on entry or exit. Reports cover voyage plans, seaworthiness, crewing, passenger and cargo information, among other matters. | `temporary_iff`, `report_iff` |
| Art. 104(1) | For serious unlicensed passage on an international voyage, revoke the certificates of competency of the master and responsible crew. Other responsible persons acting solely in that capacity fall outside this sanction. | `revoke_iff` |
| Art. 104(2) | Failure to report as required on a domestic voyage carries CNY 3,000–30,000 for the owner, operator or manager and CNY 500–5,000 for the master, responsible crew or other responsible persons. Lawful reporting excludes this provision. | `domesticFine_iff`, `fine_pending_iff` |
| Art. 104(1), backfill, namespace `CnLaw.Semantics.FixedFine.VesselClearance` | [#1771](https://github.com/lean-cn-law/lean-cn-law/pull/1771) covers unlicensed international port passage. The respective bands are CNY 3,000–30,000 and 2,000–20,000 with overlap at CNY 3,000–20,000. | `admissible_iff`, `edges1`, `edges2`, `common_positive_iff` |

`reportPlaceMapping`, `revocationPartyMapping` and `domesticBandMapping` link the listed locations, revocation group and domestic fine bands by role to the text. Four sets of boundary tests remain as anonymous `example` proofs.

Ordinary fines are tested separately by role in integer fen. Both endpoints count, one fen beyond either fails and zero denotes omission. For domestic voyages the violation is assessed first. An unresolved violation leaves the result pending regardless of amount. An application does not establish permission. Flag does not determine voyage type.

Working days are counted externally. No calendar calculation or deemed approval is inferred. Review reporting compliance under applicable rules, including comparison with [Rules on Vessel Safety Supervision](https://xxgk.mot.gov.cn/jigou/fgs/202209/t20220928_3687057.html), Arts. 10–13 of the 2022 revision. Missing records alone do not prove non-reporting. Special vessels, emergencies, treaties, seriousness and individual relief require separate review. Independent Norm comparison and legal review remain pending. No legislative defect is asserted.

## Maritime Traffic Safety Law · Does serious danger to a rescuer establish consent to withdraw?

[Maritime Traffic Safety Law of the PRC, Articles 75 and 76](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=bc74b6becf1848cd9688fe144a96576f) (`cn_04_005`, revised 29 April 2021, effective 1 September 2021 under Article 122).
Module `CnLaw.Semantics.Administrative.MaritimeTraffic.RescueWithdrawal`, namespace `CnLaw.Semantics.MaritimeTraffic.RescueWithdrawal`.

A participating vessel has received a distress signal. The operation continues and the center has expressly withheld consent. Serious danger to the vessel defeats the safety condition in Article 75. The withdrawal restriction in Article 76(2) still applies on these ordinary facts. Granting consent changes only the consent condition. See `risk_consent_grid` and `independence` for all nine combinations of established, negated and undetermined evidence.

| Provision and record | Question tested | Theorems |
| --- | --- | --- |
| Art. 75(1), `i_137` | A vessel, offshore installation or aircraft receives a signal or discovers a life in danger. Absence of serious danger to itself is required even though the extraction stores it under exceptions. Failure to save someone does not establish a lack of effort. | `effort_spec`, `effort_gap_spec`, `aircraft_before_joining` |
| Art. 76(1), `i_138[0]` | Receipt triggers immediate verification, timely organization, coordination and direction of the various forces, and designation of on-scene command. Merely timely verification falls short. | `center_spec`, `independent_timing` |
| Art. 76(1), `i_138[1]` | Participants include individuals. Check obedience to on-scene command and timely reports of progress and results separately, taking account of when results can be reported. | `participant_spec`, `field_spec`, `person_reporting` |
| Art. 76(2), `i_139[0]` | Check the center’s authority separately for suspension, resumption and termination. These decisions do not establish individual consent. | `authority_spec` |
| Art. 76(2), `i_139[1]` | Assess participation immediately before withdrawal. A request, on-scene awareness or a missing reply alone proves neither consent nor refusal. Assess actual withdrawal and its unilateral character separately. | `restriction_spec`, `withdrawal_spec` |
| Art. 76(3), `i_140` | Military participation refers the inquiry to relevant laws and administrative regulations. Pending that review, withhold affirmative ordinary findings on participant duties and unauthorized withdrawal. | `referral_spec`, `temporary_departure` |
| Arts. 75 and 76(2) | With other facts fixed, danger leaves the withdrawal restriction unchanged, and consent leaves the duty of effort unchanged. Actual withdrawal and its unilateral character require separate evidence. | `risk_consent_grid`, `independence` |
| Art. 76(1) | Check when each of five center gaps and three participant gaps is ruled out. Participation can precede receipt by the center. | `gaps_negated_iff`, `separate_triggers` |

Article 76(1) requires immediate verification and timely organization, coordination, direction and reporting. The five evidence states record immediate performance, timely but demonstrably non-immediate performance, delay, confirmed omission after the duty fell due, or insufficient evidence. If verification was timely but immediacy is unknown, keep it pending. No minute threshold is assumed.

Fix one subject, operation and time. Check geographic and temporal scope, treaties, legal status and special rules separately. Leave the effect of suspension or disputed termination open. Danger may affect the assessment of temporary departure. No conclusion follows about staying on scene, sanctions or immunity.
