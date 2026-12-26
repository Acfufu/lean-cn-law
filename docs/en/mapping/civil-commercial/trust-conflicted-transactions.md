---

## Does permission in the trust instrument excuse a sale at an unfair price?

Module `CnLaw.Semantics.CivilCommercial.Trust.ConflictedTransactions`, namespace `CnLaw.Semantics.Trust.ConflictedTransactions`

[Trust Law of the PRC](https://www.shanghai.gov.cn/nw4198/20200813/0001-4198_206.html), Articles 26–28. Adopted and promulgated on 2001-04-28, effective from 2001-10-01 under Article 74. Checked against the [NPC catalogue](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8) and the pinned cn_03_016 edition on 2026-12-26. Only this edition is modeled.

A trustee sells personal assets to the trust. The instrument permits this sale. Neither settlor nor beneficiary consents. The price is unfair and the sale causes loss to trust property. Article 28(2) supports damages if fair market pricing applies to both routes. If it qualifies consent alone, the instrument suffices to remove the prohibition. Both readings remain open for legal review. Without an applicable instrument provision, consent alone cannot excuse unfair pricing under either reading.

| Article | Projection and test | Theorems |
| --- | --- | --- |
| 26(1)–(2) | `privateUse`, `allocation`. Seeking personal benefit may breach the rule even without a gain. Each gain obtained through the breach goes into trust property. The lawful remuneration exception is item specific. | `art26_gain` |
| 27, three clauses | `conversion`, `restoration`, `conversionLoss`. Conversion requires restoration even if loss remains unresolved. Causally linked loss adds compensation. | `art27_cumulative` |
| 28(1) | `restrictedDeal`. Test own-property dealings and trades between trusts of different settlors. Either settlor or beneficiary consent suffices for the consent component. Both `priceScopes` readings interpret the same exception. A definite negative requires ruling out both transaction types or establishing the exception under the selected reading. | `art28_both`, `art28_consent`, `art28_noViolation` |
| 28(2) | `dealLoss`. Breach and resulting loss are both necessary. Opposite definite answers occur exactly for a covered transaction with instrument permission, unfair pricing and resulting loss. Limiting the qualifier to consent cannot create liability. | `art28_causation`, `art28_opposite`, `art28_direction` |
| 28 and 26(2) | Beneficiary consent can leave liability unresolved while price is open. Settlor consent with fair pricing can remove the prohibition while an independently established illicit gain still passes to the trust. | `art28_pricePending`, `art28_independentGain` |

Run `lake env lean CnLaw/Semantics/CivilCommercial/Trust/ConflictedTransactions.lean` from the repository root to replay the proofs and examples. For the sale above, set the six `Deal` fields to yes, no, yes, no, no, no. Evaluate `damages.expected` with `.bothRoutes` and `.consentOnly` and established loss. Negating loss rules out this basis for damages under both readings. With loss established but pricing unresolved, the first reading leaves damages unresolved and the second rules them out under Article 28(2).

Check one incident at a time and link loss to the particular act. Identity, valid consent, instrument construction, pricing, gain and causation require external findings. Different trusts alone do not establish different settlors. Use `.undetermined` for unresolved facts. The model leaves validity, quantum, double recovery, beneficiary standing and other claims open.
