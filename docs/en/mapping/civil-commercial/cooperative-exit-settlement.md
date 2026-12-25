## Contract performance and settlement after cooperative membership ends

Module and namespace are both `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement`.

[Law of the People's Republic of China on Farmers' Specialized Cooperatives, Articles 27–28](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_dcc36bd37f5d461d9a6b92618059b212.html) · `cn_03_021` · revised 2017-12-27, effective 2018-07-01.

For an ordinary cooperative, first establish withdrawal or expulsion separately from any application. Apply the financial year boundary in Articles 25–26 and check the processing bars in Article 51 separately. Article 62 concerns federations. The [existing proofs](cooperative-membership-exit-evidence.md) supply the termination and settlement conditions.

| Article and proof | Scope | Theorem |
| --- | --- | --- |
| [Art. 27](../../../../CnLaw/Semantics/CivilCommercial/RuralCollectiveAndCooperatives/CooperativeExitSettlement.lean#L98) | Treating a separate agreement as absent produces an extra finding of default performance exactly when the prior contract is established, the charter exception is excluded and the agreement is unresolved or established. | `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement.agreement_false_confirmation` |
| [Art. 27](../../../../CnLaw/Semantics/CivilCommercial/RuralCollectiveAndCooperatives/CooperativeExitSettlement.lean#L106) | After established withdrawal or expulsion and the close of the financial year, an unresolved agreement leaves the default duty open unless the contract premise fails or the charter exception applies. All five settlement findings retain their own status. | `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement.pending_agreement_at_exit` |
| [Art. 28](../../../../CnLaw/Semantics/CivilCommercial/RuralCollectiveAndCooperatives/CooperativeExitSettlement.lean#L120) | When termination is unresolved, a contribution, reserve share, surplus, loss or debt outside the relevant scope stays excluded. Each other item remains unresolved. | `CnLaw.Semantics.CivilCommercial.RuralCollectiveAndCooperatives.CooperativeExitSettlement.settlement_pending_iff` |

### Reading the three records

Article 27 concerns a contract already made with this cooperative before membership ended. Check the charter and the member’s separate agreement with the cooperative independently. An exception defeats the default rule without deciding whether the contract ends or the cooperative is released.

Under Article 28(1), the cooperative refunds the contribution and reserve share recorded in that member’s account in the manner and time set by its charter. Pre-termination distributable surplus follows Article 44. Under Article 28(2), the former member shares pre-termination losses and debts of this cooperative under its charter. Amounts, maturity, set-off and external liability require separate review.

The projections use the revision date as the edition key. They check the wording against the earlier models keyed by the effective date. The compressed action in Article 27 requires separate checks of the actor, prerequisite, exception and quotation. A mismatch withholds evidence for the record. An unresolved fact in a case keeps its own status.
