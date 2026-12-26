## Who may order the return of military insurance funds or benefits?

[Military Insurance Law of the People's Republic of China](https://www.nhsa.gov.cn/art/2012/4/27/art_104_6421.html) · `cn_06_021` · Adopted 2012-04-27 · Effective 2012-07-01 · Checked 2026-12-26

Module `CnLaw.Semantics.Social.MilitaryInsurance.Recovery` · Namespace `CnLaw.Semantics.MilitaryInsurance.Recovery`

An established expansion of the prescribed scope of expenditure breaches Article 37. Suppose embezzlement and appropriation have been ruled out. While diversion remains unresolved, the Article 46 order remains unresolved too. Once diversion is also ruled out, the expansion alone cannot justify that order.

| Provision | Test and result | Theorems |
| --- | --- | --- |
| 37(1) | Check earmarking, project, scope and standard. Every entity and individual must refrain from embezzlement, appropriation, diversion, changing the project, expanding the scope and changing the standard. Any failed requirement or established prohibition breach suffices. | `breach_iff`, `clear_iff` |
| 46(1) | Any of the first three acts triggers a military logistics (joint logistics) order to return funds within a set period. Discipline covers directly responsible supervisors and other directly responsible personnel. | `fund_scope`, `return_implies_breach`, `expansion_alone`, `pending_diversion` |
| 47(1) | Fraud, forged evidence or another qualifying means must be linked to the benefit actually obtained by deception. Military logistics (joint logistics) and the social insurance administration order timely return within a set period. Discipline also applies. Both articles can be triggered independently. | `benefit_scope`, `benefit_return_iff`, `no_receipt`, `concurrent_returns` |
| 48(1) | The same act must violate this law and constitute a crime for criminal liability to follow. A return order cannot establish criminality. | `criminal_scope`, `criminal_iff`, `unresolved_crime` |

Use `breach.expected` to check expenditure and `fund.expected`, `benefits.expected` and `criminal.expected` to query effects under each article. A negative answer rules out only that basis. Forgery without receipt falls outside the modeled Article 47 trigger. Other means require external confirmation of scope and causal connection. Individual responsibility, sanctions, agency coordination, exact deadlines, amounts, overlapping remedies and criminal classification remain external. Articles 44 and 45 address reporting and institutional liability separately.

The [State Taxation Administration](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193024/content.html) lists the law as fully effective. Two excerpts cover Article 37. The issuing authorities in Articles 46 and 47 come from the full quotations because the extracted statement fields omit them. Run from the repository root to inspect the text and check the module.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_021 --articles 37,46,47,48
lake env lean CnLaw/Semantics/Social/MilitaryInsurance/Recovery.lean
```
