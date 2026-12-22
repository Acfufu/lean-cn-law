## Recruitment, contract execution and unclear employment terms

Module `CnLaw.Semantics.Social.LaborHiring.EntryAndStandards`, namespace `CnLaw.Semantics.Social.LaborHiring.EntryAndStandards`.

[Labor Contract Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) · `cn_06_018` · [amendment promulgated 2012-12-28, effective 2013-07-01](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html). On 2026-12-19 all 9 excerpts matched the official text and the pinned mirror `lexifina/china-law@8cfb75cf/法律/劳动合同法`. The search identified no further amendment adopted after 2026-08-28.

| Article | Test and limits | Theorem |
| --- | --- | --- |
| 7 | Employment starts on the first day of work. If the roster is missing, the relationship has still begun. Before work starts this test says nothing about the employer’s overall roster duties. | `hiring_roster_gap` |
| 8 | For a question already asked, the information must be both basic and directly related to the contract. A separate output checks failure to answer truthfully within that scope. The employer’s proactive disclosures are outside this test. | `hiring_inquiry_limits` |
| 9 | Withholding a resident ID or another credential, demanding security or taking property under another name each suffices. A demand alone suffices for security. Taking property requires receipt. Inspection alone does not establish withholding. | `hiring_ban_alternatives` |
| 8, 9 | Unconfirmed parties or recruitment context leave the inquiry right, failure to disclose and prohibition test unresolved. | `hiring_unverified_scope` |
| 11 | For a new hire who has started work, absence of a simultaneous written contract and unclear pay trigger the collective pay standard. Equal pay for equal work applies if there is no collective agreement or it omits pay. | `hiring_initial_wage` |
| 16(1) | Agreement and a signature or seal from each party on the same text satisfy the express requirements. An employer seal and a worker signature can suffice. | `hiring_execution_test` |
| 16(2) | Each party must hold a copy. Possession by the employer alone fails this test. | `hiring_copy_distribution` |
| 7, 16 | Work may have started without the worker’s signature or seal. Conversely, both parties may agree and execute the text before work starts and before the worker receives a copy. | `hiring_start_vs_execution` |
| 18 | A dispute caused by unclear terms permits renegotiation. Once negotiations fail, the collective agreement takes priority for the matter it covers. | `hiring_dispute_sequence` |
| 18 | After failed negotiations without a relevant collective standard, pay follows equal pay for equal work. Working conditions and similar standards follow national rules. Coverage of pay does not imply coverage of working conditions. | `hiring_dispute_fallback` |
| 11, 18 | When both triggers hold and pay negotiations fail, both routes give the same result for each pay basis, even when collective coverage is uncertain. | `hiring_pay_alignment` |
| 11, 18 | Without an established negotiation failure, Article 11 still gives equal pay where its conditions hold and no collective pay standard exists. The Article 18 route remains negative or unresolved according to the evidence of failure. | `hiring_pay_before_failure` |
| 11, 16, 18 | Ineligible parties, an inapplicable setting or inconsistent evidence leave all relevant outputs unresolved. No exemption follows. | `hiring_contract_scope` |

Each test uses one employer and worker. The first input confirms the parties, context and consistency of the evidence. Mark that input unresolved for conflicting records. A negative result concerns only the stated route. Direct relevance, authenticity, the cause of the dispute and collective coverage require external findings. Absence of an agreement and omission of the matter share one negative input. Missing evidence stays unresolved. A lack of talks alone does not establish failure. The model does not select a rule for disputed priority or determine overall validity, wages or penalties.

The [existing formation topic](labor-contract-formation.md) covers the Article 10 writing deadline. The [pending liability proposal](https://github.com/lean-cn-law/lean-cn-law/pull/1781) addresses Article 84 consequences of recruitment violations. Neither issue is registered here.
