## Withdrawal during a guarantee period and later acknowledgment of a notice

Module `CnLaw.Semantics.CivilCommercial.Contracts.GuaranteeWithdrawal`, namespace `CnLaw.Semantics.Contracts.GuaranteeWithdrawal`.

Articles 31, 33 and 34 of the [Supreme People’s Court interpretation on the security system under the Civil Code](https://www.court.gov.cn/zixun/xiangqing/282721.html), Judicial Interpretation No. 28 of 2020, adopted on 25 December 2020 and effective from 1 January 2021.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 31(1) | For an ordinary guarantee, assume the creditor withdrew timely proceedings against the debtor and the guarantor seeks discharge. Before expiry, if no new filing has been found, whether the creditor will sue again or reapply for arbitration remains open. This ground for discharge fails for now (`.negated`), leaving ultimate liability undecided. After expiry, the ground remains unresolved (`.undetermined`) if the filing history is unclear and is established (`.established`) if no new filing was made before expiry. | `general_iff`, `still_open` |
| 31(2) | For a joint and several guarantee, timely proceedings against the guarantor followed by withdrawal still establish exercise of rights if the copy was served on the guarantor. The two paragraphs address different defendants and conditions. | `joint_iff`, `withdrawal_boundaries` |
| 33 | For an invalid guarantee the issue is compensation. The court must uphold the guarantor’s plea against compensation where rights were not lawfully exercised within the period. | `invalid_iff` |
| 34(1)–(2) | Verify expiry and timely exercise separately. Discharge on this ground requires expiry without lawful exercise. An affirmative finding under Article 31(2) defeats this ground. | `extinction_iff`, `service_blocks_extinction` |
| Art. 34(2) notice | A signature, seal or fingerprint on a written demand after discharge does not sustain a request for continued liability. Proof of a new guarantee creates an exception and cannot be inferred solely from a signature. | `notice_iff`, `signature_alone` |
| Sources | Check each paragraph and supporting provision. | `provision_locations` |

Verify periods and procedural facts separately. A single withdrawal or absence of service does not establish that no rights were exercised. Proof of a new guarantee does not revive the old one or decide the new claim.
