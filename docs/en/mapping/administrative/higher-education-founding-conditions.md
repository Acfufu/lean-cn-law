---

## Higher Education Law of the PRC · Do two principal discipline categories suffice to establish a university or an independently established college?

Module `CnLaw.Semantics.Administrative.HigherEducation.FoundingConditions` · Namespace `CnLaw.Semantics.HigherEducation.FoundingConditions`

[Articles 24–26](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html) of `cn_04_035`. The [second amendment](https://hbj.nea.gov.cn/xxgk/fdzdgknr/hbjgfl/flwj/202311/t20231105_196016.html) took effect on promulgation, 2018-12-29. Checked 2026-12-26.

Suppose all other requirements are met. Two distinct nationally prescribed categories serve as principal disciplines. A university needs one more. These articles impose no such count on an independently established college. Both fail if research strength is insufficient, even with the count unresolved.

| Provision | Test and boundary | Public theorems |
|---|---|---|
| Art. 24 | The national higher education development plan, national interests and public interests all apply. Meeting the first two cannot cure failure of the third. | `public_interest_required` |
| Art. 25(1)–(2) | Every school must meet the basic Education Law conditions. Universities and independently established colleges also need relatively strong teaching and research capacity, relatively high teaching and research standards, appropriate scale and the ability to provide education at undergraduate level and above. | `school_requirements`, `missing_research_strength` |
| Art. 25(2) | Only universities face the additional count. Two categories fall short. Three or four meet the threshold. With a known count, the two results differ exactly when the count is below three and the college result is not negative. | `inclusive_minimum`, `too_few`, `two_three_four`, `university_vs_college`, `classification_matters` |
| Art. 25(2) | If the count is unknown, a failed shared requirement makes the university result negative. Otherwise the result remains unresolved. | `unknown_count` |
| Art. 25(2)–(3) | The State Council sets standards for schools. For other higher education institutions, an authorized relevant department or provincial-level government must follow State Council principles. | `standard_routes` |
| Art. 26 | Check name correspondence with level, type, discipline categories, scale, teaching and research standards. At three categories with all else met, correspondence with research standards determines the result. | `naming_at_threshold` |

After importing the module and opening the namespace, run `#eval review.expected .university (fun _ => .established) (some 2)` for `.negated`. Change `.university` to `.independentCollege` to obtain `.established`. Run each plausible category separately if classification is pending. Count distinct categories once across majors. Pass `none` for an unknown count. Supply external findings per criterion. Any negative defeats the conjunction, all positive establish it and the rest stay unresolved.

`standard.expected` checks rulemaking separately. Provincial-level governments include provinces, autonomous regions and municipalities directly under the central government. Use `none` for uncertain classification including authorization, and `some .outside` for a known outsider. For other institutions a proven departure from the principles defeats even an uncertain maker. The model leaves detailed standards, name suitability and capacity findings to external assessment. It decides no approval, denial or remedy. See [filing and approval](higher-education-establishment.md) for Articles 27–30.

Article 68 distinguishes other schools (such as higher specialized colleges) from other higher education institutions. Use `otherSchool` only for a confirmed school outside the two categories in Article 25(2). For other institutions and approved research institutions undertaking graduate education, assess the application of school provisions and the school-specific exception under Article 68(3) separately.
