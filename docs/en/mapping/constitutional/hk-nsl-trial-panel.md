## Can a judge designated only for another court fill the third seat in a non-jury trial?

[Articles 44–46 of the Law of the People’s Republic of China on Safeguarding National Security in the Hong Kong Special Administrative Region](https://wb.beijing.gov.cn/home/zwxx/zcfg/flfg/202407/t20240704_3738222.html) [took effect in Hong Kong on 30 June 2020](https://www.info.gov.hk/gia/general/202006/30/P2020063000961.htm). The model uses the 2020-06-30 edition of `cn_02_047`.

Suppose the Secretary for Justice issues an Article 46 certificate for a prosecution in the Court of First Instance of the High Court. Three judges sit without a jury. If the third judge holds a designation only for the District Court, the panel fails the same-court requirement. If the High Court designation remains unverified and all other conditions hold, the answer remains open.

[TrialPanel.lean](../../../../CnLaw/Semantics/Constitutional/HongKongNationalSecurity/TrialPanel.lean) uses `CnLaw.Semantics.Constitutional.HongKongNationalSecurity.TrialPanel` as both module and namespace. See the [coverage entries](../../../../data/semantic_coverage/hk-nsl-trial-panel.json).

| Provision | Test | Theorems |
|---|---|---|
| Art. 44(1)–(3) | The Chief Executive designates judges from the five listed groups and may also designate deputy or temporary judges. Consultation is optional. Specified conduct bars designation or ends it during service. Verify designation for this court and exclude a term once one full year has elapsed. | `termBoundary`, `serving_iff`, `serving_rejected_iff` |
| Art. 45 | Other Hong Kong laws govern this issue only if neither Article 46 nor another special provision overrides them. A confirmed override controls even when issuance is unresolved. | `residual_status` |
| Art. 46(1) | Protection of State secrets, foreign factors, juror or family safety and other accepted grounds support discretion. Check the forum and actual issuance independently. | `discretion_iff`, `discretion_excluded_iff`, `special_status` |
| Arts. 46(1) and 44(3) | When triggered, require exactly three distinct designated judges of this court and no jury. Separate inapplicability, compliance, failure and uncertainty. | `panel_outside_iff`, `panel_pass_iff`, `panel_fail_iff`, `panel_unresolved_iff` |
| Art. 46(2) | In applicable provisions, references to the jury and its verdict refer to the judges and their fact-finding function respectively. Other terms remain unchanged. If the certificate triggers this rule but the term is unidentified, the result remains pending. | `reading_status` |

Count each judge once by stable identifier. An incomplete roster leaves the count open. A jury defeats an applicable non-jury requirement even if the count is unknown. Term and conduct evidence must concern the designation under review.

The module reuses the term, termination and certificate rules in JurisdictionAndProcedure and the courts and residual rule in MeasuresOfficeAndSupplementary. Eligibility, term dates, conduct, grounds, certificate validity and the roster require external findings. Absence of a certificate does not establish a jury requirement. Judgment validity and remedies are outside scope. From the repository root run `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_047 --articles 44,45,46 --file CnLaw/Semantics/Constitutional/HongKongNationalSecurity/TrialPanel.lean` and `lake env lean CnLaw/Semantics/Constitutional/HongKongNationalSecurity/TrialPanel.lean` to check text alignment, proofs and examples. Formal full-article verification remains a separate check.
