## When does a commercial bank takeover start, and who organizes or oversees liquidation?

Module `CnLaw.Semantics.CivilCommercial.CommercialBank.TakeoverAndExit`, namespace `CnLaw.Semantics.CommercialBank.TakeoverAndExit`.

The [Commercial Bank Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html) (cn_03_008) was amended for the second time and promulgated on 2015-08-29, effective 2015-10-01. The excerpts match the pinned mirror `lexifina/china-law@8cfb75cf/法律/商业银行法`. The [official list of laws in force](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) records the 2015 amendment. As of 2026-12-19, the search found no amendment or repeal adopted after 2026-08-28.

The regulator here is the banking regulatory authority under the State Council. Meeting the takeover conditions permits intervention. Takeover alone does not establish termination of the bank.

| Article | Boundary tested | Proofs |
| --- | --- | --- |
| 64 §1 | An actual or possible credit crisis must seriously affect depositors’ interests. Uncertainty about a risk does not establish its possibility. Takeover remains discretionary. | `bank_takeover_conditions`, `bank_takeover_wrong_parties` |
| 66 §§1–2 | The takeover body’s management powers start on implementation. At offsets of −1, 0 and 1 days the start has respectively not been reached, been reached and been reached. A missing offset leaves the answer open. | `bank_takeover_day`, `bank_takeover_missing`, `bank_takeover_adjacent` |
| 69 §1 | A need to dissolve due to division, merger or a charter ground triggers an application to the regulator with reasons and a repayment plan. The duty can arise before the approval required for dissolution. | `bank_dissolution_application`, `bank_dissolution_unverified` |
| 69 §2 | On the dissolution route alone, actual dissolution triggers regulatory oversight of liquidation and supplies a ground for termination. Approval alone does not establish dissolution. | `bank_exit_dissolution_effect` |
| 70 | The regulator must promptly organize the liquidation group when the bank is revoked because its operating licence was withdrawn. Revocation with an unknown basis establishes a termination ground but leaves this duty open. | `bank_exit_revocation`, `bank_exit_distinct_triggers` |
| 71 §1 | Inability to pay due debts and regulatory consent are cumulative. Even with both, the court’s duty to organize the liquidation group depends on an actual bankruptcy declaration. With no other cause, the termination ground follows that declaration too. | `bank_exit_declaration`, `bank_exit_declaration_effect`, `bank_exit_other_parties` |
| 72 | The preceding liquidation routes support reading the list as alternatives. Any one event suffices. Only three negative findings rule out all grounds. Remaining cases are unresolved. | `bank_exit_alternatives`, `bank_exit_unknown_bank` |

Each assessment concerns one commercial bank. A wrong or unconfirmed party leaves the case unresolved. The caller marks disputed facts as undetermined. A disproved necessary condition or a confirmed alternative can still decide the result. Article 66 takes the observation date minus the implementation date in whole days and tests only whether the start has been reached.

The models do not assess continuing powers, actual filing, validity of declarations, payment amounts or priorities, or the date legal personality ends. Article 71 paragraph 2 is outside scope. The proofs cover the stated decisions only and establish no legislative defect.
