## When may a charity demand correction, terminate an agreement and seek return of property?

[Charity Law of the People's Republic of China, Articles 59, 60 and 81](https://mzt.fj.gov.cn/mgj/flfg/202409/t20240906_6513071.htm) (cn_06_024), amended on 29 December 2023, effective 5 September 2024 under [Presidential Order No. 16](https://www.mod.gov.cn/gfbw/qwfb/16277105.html). The pinned text is in corpus/national/cn_06_024/articles.

Module `CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid`, namespace `CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid`. This module uses TrustsAndProperty and InformationDisclosure.

Suppose a valid aid agreement caps expenditure for the period at CNY 100. All other departures and other serious breaches have been ruled out. Spending CNY 100 gives no ground for correction. Spending CNY 100.01 gives the charity a right to demand correction. If refusal remains unresolved, so does the right to terminate and seek return. At CNY 99.99 the answer changes if the agreement requires spending exactly CNY 100. The parties supply these amounts.

| Provision and record | Test and output | Universal proofs |
| --- | --- | --- |
| 59(1) i_90[0–1] | principles and exclusion check openness, fairness and impartiality plus direct or disguised designation of a person with an interest involving a manager. A relationship alone does not establish designation. | `selection_status` |
| 60(1) i_91[0] | signing covers permission as needed, mutual rights and obligations, purpose, amount and manner of use. Need and a valid agreement are separate. amountMismatch compares integer fen. Equality satisfies either term. Excess breaches both. A `shortfall` depends on whether full use is required. | `amount_status`, `shortfall` |
| 60(2) i_92[0–2] | stewardship separates care from agreed use. cure resolves the pronoun in the quotation to the beneficiary. Departing from agreed use or another serious breach supports correction. recovery additionally requires refusal to correct that matter. | `assessment_status`, `settlement_status`, `settlement_rights`, `over_limit` |
| 81(1) i_127[0] | notice lists missing and unresolved disclosures separately for each recipient, covering aid standards, workflow and working rules. It applies to charities and trustees of charitable trusts. | `notice_review_status` |

`assessment_status` and `settlement_status` check all five outputs for general terms and monetary settlement respectively. With a valid agreement, another proven serious breach supports correction even when spending is unknown. If all other use departures are ruled out, misuse remains unresolved in this case.

Selection and notice findings do not determine agreement validity here. Article 81 leaves the list open. Relationship, validity, interpretation, accounting period, seriousness and refusal require external evidence. Use settle for a ceiling or exact amount, including uncertainty between the two. Use assess for other terms, keeping unresolved departures open. Absence of an agreement excludes only this contractual route. The model does not infer exercise of rights, an amount to return or administrative liability.

Run these commands from the repository root for lexical preflight followed by module and projection checks.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_06_024 --articles 59 60 81 --file CnLaw/Semantics/Social/CharityLaw/BeneficiaryAid.lean
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Social.CharityLaw.BeneficiaryAid
```
