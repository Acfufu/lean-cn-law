---

## Investment by Taiwan Compatriots · Disposition, reinvestment and remittance

[Law of the PRC on the Protection of Investment by Taiwan Compatriots, second amendment of 28 December 2019](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_cc91604ef2b44c45a63e8d79d241046f.html) (`cn_05_018`). The amending decision took effect on 1 January 2020 under [Presidential Order No. 41](https://www.cac.gov.cn/2019-12/28/c_1579070944286804.htm).
Module `CnLaw.Semantics.Economic.CrossStraitInvestment.Proceeds`, namespace `CnLaw.Semantics.Economic.CrossStraitInvestment.Proceeds`. Investor status is established separately. Each query concerns the same asset or funds. Categories may overlap. Facts may be established, negated or undetermined.

| Provision | Boundaries tested | Public theorems |
| --- | --- | --- |
| Art. 5 | Invested property, industrial property rights, investment returns and other lawful rights and interests are covered. Transfer and inheritance have separate legal requirements. Excluding the first three categories leaves the result open if the residual category is unresolved. | `disposition_iff`, `unlisted_right`, `independent_paths` |
| Art. 6 ¶¶1–2 | Other forms of contribution require case-specific assessment. The source of investment returns under paragraph 2 can be established while the form under paragraph 1 remains unresolved. | `investment_iff`, `residual_and_returns` |
| Arts. 5 and 6 ¶1 | Both provisions list industrial property rights. Eligibility as a form of contribution does not establish legal compliance for transfer or inheritance. | `industrial_property` |
| Arts. 5 and 6 | Within one account, the asset must qualify under Article 5, meet the legal conditions for transfer and have a basis under either paragraph of Article 6. Exclusion requires ruling out all covered interests, ruling out lawful transfer or ruling out both contribution routes. | `transferContribution_iff`, `transferContribution_excluded_iff` |
| Arts. 5 and 6 | A nonempty set of accounts supports the proposal if all support it and excludes it if all exclude it. Disagreement or an unresolved account leaves the result open. | `reviewTransfer_iff`, `reviewTransfer_pending_iff` |
| Arts. 5 and 6 | If A rules out lawful transfer and B rules out both Article 6 routes, the two accounts together exclude the proposal. | `no_cross_case_support` |
| Art. 10 | Check lawfully obtained investment returns, other lawful income and funds after liquidation separately. If returns are the sole basis and lawful acquisition is unclear, even an otherwise eligible destination remains unresolved. Starting liquidation alone does not establish post-liquidation funds. | `remittance_iff`, `pending_return`, `liquidation_boundary` |
| Arts. 6 ¶2 and 10 | Funds after liquidation confirmed to be distinct from investment returns can qualify for remittance to Taiwan without qualifying as returns for reinvestment. Conversely, lawful investment returns can fall under Art. 6 ¶2 while neither remittance route meets its conditions. | `remittance_without_returns`, `reinvestment_without_remittance` |

The other income and post-liquidation categories include an assessment of the investor's lawful entitlement. The legal requirements for each remittance destination are checked separately. Investor status, market access, liquidation distributions, foreign exchange procedures and transaction validity are outside the model. Exclusion from Art. 6 ¶2 leaves paragraph 1 open for assessment. This module is aligned to authoritative edition `2019-12-28` and registered for per-article statutory-text-to-rule verification (NormVerify): Articles 5 and 6 verify completely, while Article 10 honestly remains partial because upstream norm extraction omits the lawful-acquisition qualifier “依法获得的” (mapped verbatim unprojected while the executable `remittance` rule strictly checks `lawfulReturn`).

### Can a contribution by transfer rely on both articles?

Under [Articles 5 and 6 in the official text](https://www.gwytb.gov.cn/zccs/bszn/tbqy/protect/law/202004/t20200416_12266007.htm), consider an investor proposing to transfer an asset as a contribution. Account A identifies machinery but rules out a lawful transfer. Account B supports transfer of the property but rules out every contribution form and any return on investment. Neither account supports the proposal. The machinery in A cannot be combined with the transfer conditions in B.

| Paragraph and projection | Test within each account |
| --- | --- |
| Art. 5(1) `art5NormProj` | `i_6[0]` places the modes of disposition first. The decoder restores the statutory word order and rejects omission of any asset class or the legality qualifier. Succession cannot substitute for transfer here. |
| Art. 6(1) `art6p1NormProj` | `i_7[0]` distinguishes freely convertible currency, machinery and equipment, other tangible goods, industrial property, non-patented technology and the residual. Either kind of tangible goods suffices. The residual is assessed separately from other lawful interests in Article 5. |
| Art. 6(2) `art6p2NormProj` | `i_8[0]` identifies returns from investment as a separate basis for reinvestment. The two articles share the same findings on industrial property and returns. Either paragraph of Article 6 can supply a basis. |

Each projection matches one complete paragraph. The Article 6 tests reject deletion of “等” in paragraph 1 or “投资获得的” in paragraph 2. The caller supplies the classification and legal conditions for each account.

Changing only A to allow transfer leaves the accounts divided. If B then establishes investment returns, both support the proposal on different grounds. With B alone, if the residual form is unresolved and all other grounds remain excluded, the result stays open.

The caller supplies all plausible accounts of the same asset and transaction. Unanimity is a convention for assessing evidence. The model imposes no transfer requirement on other investments and decides neither transaction validity nor remedies.

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_018 --articles 5 6` to inspect the three paragraphs and `lake env lean CnLaw/Semantics/Economic/CrossStraitInvestment/Proceeds.lean` to replay the proofs and synthetic cases.
