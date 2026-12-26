---

## Who may inspect medical records or sue when a hospital temporarily restricts visits?

Module CnLaw.Semantics.Administrative.MentalHealth.ContactAndRecords, namespace CnLaw.Semantics.MentalHealth.ContactAndRecords

The Mental Health Law of the PRC (`cn_04_059`) was adopted on 2012-10-26 and took effect on 2013-05-01 under Article 85. The [Beijing Municipal Health Commission text](https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992810.html) incorporates the amendment effective 2018-04-27 under [Presidential Order No. 6](https://renda.bjtzh.gov.cn/renda/zlk/flfg/2026052215393887662/index.shtml).

A hospital temporarily restricts visits during an inpatient's acute episode. Even if personal access could adversely affect treatment, the reading here applies the Article 47 exception to the patient alone. The guardian retains inspection and copying rights. A close relative who is not a guardian may sue under Article 82 despite lacking access under Article 47.

| Provision | Scope | Theorems |
|---|---|---|
| Art. 46 para. 1 sentences 1–2 | Institutions and staff must respect covered inpatient rights, including communication and visits. Within that scope a restriction must be temporary and have at least one ground, an acute episode or the purpose of preventing interference with treatment. Even both grounds cannot justify a lasting restriction. | `respect_cases`, `ban_cases`, `temporary_limit_preserves_rights` |
| Art. 47 para. 1 sentence 1 | Check compliance by institutions and staff per required item, including condition, treatment, medication, restraint and isolation. Each needs a truthful entry and truthful disclosure to the patient or guardian or both. | `documentation_cases` |
| Art. 47 para. 1 sentences 2–3 | Unresolved treatment risk leaves the patient's inspection and copying entitlement open. A proposed institutional retention period of 29 completed calendar years fails, 30 qualifies and an unknown term remains open. No start date or destruction permission follows. | `access_cases`, `retention_cases` |
| Art. 82 para. 1 | Patients, guardians and close relatives may sue according to law if they believe an administrative authority, medical institution or other relevant entity or individual violated this law and thereby infringed the patient's lawful rights. No prior proof of infringement is required here. Admissibility and success remain open. | `suit_cases`, `relative_can_sue_without_access` |

Article 47 names the patient and guardian. Article 82 also names close relatives. The model uses `relativeOnly` for close relatives without guardianship and `outsider` only when all three roles have been ruled out. An example checks both lists against the decisions for every role with treatment risk ruled out and both allegations established.

Clinical findings, scope and roles require external assessment. Use guardian for overlapping kinship and guardianship. Evaluate alternative roles separately when uncertain. Facts may be established, negated or unresolved. Negation dominates conjunction and affirmation dominates disjunction. Other legal grounds remain open.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_059 --articles 46 47 82` to compare six passages, then `lake env lean CnLaw/Semantics/Administrative/MentalHealth/ContactAndRecords.lean` to check the proofs and examples preceding the projections.
