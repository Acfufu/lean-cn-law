## Can a union intervene if an underground danger can be removed?

Module `CnLaw.Semantics.Ecology.CoalLaw.EmergencyResponse` · Namespace `CnLaw.Semantics.CoalLaw.EmergencyResponse`

The [Coal Law of the People’s Republic of China](https://www.mee.gov.cn/ywgz/fgbz/fl/200802/t20080202_117973.shtml) (`cn_07_010`) originally took effect on 1996-12-01 under Article 67. The model uses the [fourth amendment](https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/fl_01/201611/t20161107_352519.shtml) [effective 2016-11-07](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=51662). Each article has one paragraph. Article 2 supplies the scope.

| Provision | Facts and test | Proofs |
| --- | --- | --- |
| 34(1) | An underground emergency threatens workers’ lives and cannot be eliminated. Either the person in charge at the work site or a safety manager qualifies for both duties. | `response_iff` |
| 34(1) | Check immediate organization of workers’ evacuation from the danger zone separately from timely reporting to the relevant officials. Performance and timing require external evidence. | `breach_status` |
| 34(1) | A safety manager who reports promptly may still breach the evacuation duty. With other conditions met and no immediate organization of evacuation, uncertainty about removability leaves this breach unresolved. | `report_no_substitute` |
| 35(1), both sentences | The coal mine enterprise’s union discovers management giving unlawful orders or forcing workers to take risks, or finds an obvious major accident hazard during production. Apply possible danger to workers’ lives to all grounds or only the last. Check the union’s proposal right, management’s duty to decide promptly and the union’s rights to criticize, report and accuse upon refusal to act. | `intervention_status` |
| 35(1), both sentences | With the hazard alone, both readings require the risk to life. Submission affects the decision duty and subsequent accusation right. The latter also requires refusal to act. | `hazard_route` |
| 35(1), sentence 2 | With unlawful orders alone, danger to life ruled out, a proposal submitted and management refusing to act, only the last-ground reading supports reporting. | `scope_disagreement` |
| 34(1) and 35(1) | A removable danger leaves Article 34 untriggered. The union discovers forced risk-taking with possible danger to life. Both readings support a proposal. The duty to decide promptly arises in this procedure upon submission. The right to criticize remains unresolved until refusal is established or ruled out. | `removable_union_route` |

Neither reading is treated as authoritative. Requiring actual submission of a qualifying proposal for the subsequent procedure is a contextual assumption pending review. Delay alone does not establish refusal. With unlawful orders alone, a proposal submitted and refusal established, uncertain danger to life leaves the reporting right unresolved under the broad reading and established under the narrow one.

Run `lake env lean CnLaw/Semantics/Ecology/CoalLaw/EmergencyResponse.lean`. The model sets no fixed number of minutes and leaves independent duties to act, other remedies, allocation of responsibility and criminal liability open.

Failure to trigger Article 34 does not authorize continued work. Under the [Coal Mine Safety Regulations, Article 19(1)(5)](https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/xzfg/202602/t20260203_594029.shtml) ([State Council Order No. 774, effective 2024-05-01](https://xzfg.moj.gov.cn/front/law/detail?LawID=1706)), safety management bodies and personnel who discover an emergency threatening safety may demand an immediate halt to work in the danger zone and withdrawal of workers. This separate right is outside the model.
