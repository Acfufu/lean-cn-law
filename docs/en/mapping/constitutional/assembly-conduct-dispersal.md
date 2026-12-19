---

## Conduct and police intervention at assemblies, processions and demonstrations

[Law of the PRC on Assemblies, Processions and Demonstrations](https://www.gjxfj.gov.cn/2009-08/27/c_139952810.htm) · cn_02_015 · [Amendment effective 2009-08-27](https://www.caac.gov.cn/PHONE/XXGK_17/XXGK/FLFG/201601/t20160112_26500.html) · [List of laws in force on 2026-08-28](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) · Checked 2026-12-18

Module `CnLaw.Semantics.Constitutional.Assembly.ConductDispersal` · Namespace `CnLaw.Semantics.Assembly.ConductDispersal`

The official page uses half-width colons before the lists in Arts. 7 and 27. The fixed mirror `lexifina/china-law@8cfb75cf/法律/集会游行示威法` uses full-width colons. The excerpts stop before those marks. Each assessment concerns one event within the law’s scope. Missing or conflicting evidence leaves the fact unresolved.

| Provision | Conditions and limits | Theorems |
| --- | --- | --- |
| 5 | Carrying a weapon, controlled knife or explosive, using violence or inciting violence each triggers a prohibition. Object classification is external. | `assembly_prohibited_iff` |
| 20 | Police responsible for traffic may temporarily vary enforcement of traffic rules to facilitate a lawful procession. | `procession_traffic_iff` |
| 21 | If unforeseen circumstances prevent a procession in progress from following its permitted route, the police officer in charge on site may reroute it. Traffic duty alone does not establish this power. | `procession_reroute_iff`, `procession_distinct_roles` |
| 25.1 | Check purpose, manner, banners, slogans, starting and ending times, location, route and other permit terms. Departure is established if and only if at least one deviation is confirmed. It is ruled out if and only if all deviations are ruled out. Otherwise the result remains undetermined. | `assembly_departure_clear`, `assembly_departure_established_iff`, `assembly_departure_undetermined_iff` |
| 26 | A public security violation, criminal activity or incitement to crime independently triggers the prohibition. Each fact is assessed separately. | `assembly_order_breach_iff` |
| 27.1(1) | Where an application is required, failure to apply as required or failure to obtain permission suffices. Check exemptions and deemed permission first. | `assembly_permit_ground` |
| 27.1 | Police must intervene on any application or permission ground, departure from any of 7 listed terms, or a danger to public safety or serious disruption of social order during the event. Established danger suffices despite other unknowns. Departure solely from another permit term breaches Art. 25 without triggering this paragraph. | `assembly_stop_grounds`, `assembly_other_only`, `assembly_danger_despite_unknown` |
| 27.2 | A statutory ground and disregard of police intervention empower the officer in charge to order dispersal. Forced dispersal requires clear notice of the deadline and exit route followed by refusal to leave within the limit. Removal or immediate detention also requires personal refusal and continued presence. Denied notice combined with asserted refusal leaves both coercive steps unresolved. Subsequent events cannot make another permit term alone sufficient. | `assembly_order_authority`, `assembly_dispersal_steps`, `assembly_personal_refusal`, `assembly_notice_conflict`, `assembly_other_no_escalation` |
| 27.3 | Police may remove or immediately detain a participant for qualifying cordon crossing, entry into the specified area or other unlawful or criminal conduct without refusal under para. 2. Negative or uncertain participant status leaves this assessment unresolved. | `assembly_direct_grounds`, `assembly_nonparticipant`, `assembly_independent_paths` |

Art. 27 para. 2 is read with Art. 23 of the [Implementing Regulations](https://xzfg.moj.gov.cn/front/law/detail?LawID=345) as revised on 2011-01-08. The notice sets the time limit. The provision specifies no fixed number of minutes. The model checks procedure only. Necessity of particular measures and other national rules require separate review. Under para. 3, physical location alone does not settle crossing or entry. If the effect of permission or approval is unclear, the corresponding fact remains unresolved.

Arts. 20 and 21 address traffic and rerouting separately. Other actors’ powers and the effect of actual rerouting on permit terms require separate assessment. Only para. 1 of Art. 25 is covered. See the [permit topic](assembly-permits.md) for applications, distance and time boundaries. Overall legality, criminal liability and administrative penalties are outside scope.
