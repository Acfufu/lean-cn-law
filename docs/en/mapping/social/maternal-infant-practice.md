## Does an institutional permit suffice for prenatal diagnosis? When does fetal sex identification trigger discipline?

Module `CnLaw.Semantics.Social.MaternalInfantHealth.Practice`, namespace `CnLaw.Semantics.Social.MaternalInfantHealth.Practice`.

The [PRC Maternal and Infant Health Care Law](https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992827.html) (cn_06_011) took effect on 1995-06-01. It was amended on 2009-08-27 and [again on 2017-11-04](https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm), effective the next day. Article 33(2) no longer lists home birth attendants. The five paragraphs were compared with `corpus/national/cn_06_011/articles`.

| Provision | Test | Theorems |
| --- | --- | --- |
| 32(1) | For each service, the medical institution must meet both the conditions and technical standards prescribed by the State Council health authority and have permission from a local health authority at county level or above. | `institution_status` |
| 33(1)–(2) with 32(1) | Genetic disease and prenatal diagnosis require provincial health authority assessment of staff. Premarital examinations, ligation and pregnancy termination surgery require local health authority assessment at county level or above, including county level. All require a corresponding qualification certificate. | `practitioner_status`, `access_iff`, `access_pending` |
| 32(2) | The ban on technical fetal sex identification applies to anyone unless medically necessary. | `forbidden_status` |
| 37 | Either issuing a relevant false medical certificate in breach of this law or identifying fetal sex in breach of this law triggers administrative discipline of maternal and infant health workers by a medical institution or health authority according to the circumstances. | `discipline_iff`, `discipline_negated_iff`, `discipline_pending_iff` |
| 37 with 32(2) | Serious circumstances additionally trigger cancellation of practice qualifications under law. Medical necessity leaves independent breaches of this law concerning that identification and unlawful false certification intact. | `cancellation_status`, `need_controls`, `independent_proof` |

The module checks all inputs to `accessRule.expected` against the access test, with institutional permission first and personal assessment second. It checks `banRule.expected` against the prohibition and each output of `disciplineRule.expected` against its own trigger, discipline first and cancellation second.

With conditions, standards, provincial permission and the corresponding certificate confirmed, provincial assessment meets these thresholds for prenatal diagnosis. Changing only the highest confirmed assessment level to county fails the test. If provincial assessment is still under investigation, a county record alone cannot rule it out. With conditions, standards and the certificate confirmed, county permission and county assessment meet these statutory thresholds for premarital examinations. Use `none` for unknown authority level and `some .absent` for confirmed absence of a qualifying authority. A failed requirement defeats the conjunction. Otherwise any unresolved requirement keeps it pending.

For a confirmed worker who used technical means with neither another breach nor unlawful false certification, uncertain medical need leaves discipline pending. If medical need is ruled out, discipline follows even if severity and hence cancellation remain unresolved. A separate breach must concern the same identification and violate this law. Severity must concern the relevant conduct. Severity, breaches and medical need require external findings. The model does not select sanctions or decide enforcement or remedies.

The 2023 revision of the [Implementing Measures](https://www.jiangyin.gov.cn/doc/2025/06/25/1369741.shtml), Articles 23 and 35, separately address designated institutions for suspected sex-linked disease, provincial licensing of diagnostic institutions and staff and county permission for prenatal screening institutions. These tests cover only necessary statutory conditions. Permission and assessment are distinct. Passing does not establish overall legality.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_011 --articles 32 33 37` to inspect the paragraphs. Run `lake env lean CnLaw/Semantics/Social/MaternalInfantHealth/Practice.lean` to recheck every `example` in the module. At the topic commit, run `python3 scripts/build_norm_verify.py --report --coverage-base f3c669ed6ddef880e3c75ebd9ac9b8df0f8e8e49` to check whole-article coverage.
